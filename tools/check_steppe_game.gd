extends Node
## Menüden açılan oyun (scenes/kul_bozkiri.tscn), pencere açmaz: menüden giriş, deneme tuşları, duraklatma ve ayarlar,
## ölünce 1. oda, son odadan sonra bitiş ekranı, ana menüye dönüş, kayda yazmama, eski bölümden hiçbir şey yüklememe.
## Odaların ve dövüşün kendisini bozkırın öteki denetimleri dener (check_steppe, check_steppe_fight ...): sahne onlarınkini miras alır.
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır; kayıt bulursa çıkar.
## godot --headless --fixed-fps 60 --path . res://tools/check_steppe_game.tscn

const MENU := "res://scenes/main_menu.tscn"
const GAME := "res://scenes/kul_bozkiri.tscn"
const TRIAL := "res://scenes/trial/steppe.tscn"
const OLD_GAME := "res://scenes/game.tscn"
const OLD_PARTS: Array[String] = ["chapter1", "game_world", "forest_spirit", "hearth", "detour", "dialog", "boss_bar", "chapter_end", "mist_wolf", "corruption_shade", "lesser_spirit"]
const DEATH_TIME := 1.3                  ## Ölüm hareketinin süresi (sn)

class Late extends Node:
	signal done
	func _process(_delta: float) -> void:
		done.emit()


## Koşu sırasında motorun ve betiklerin yazdığı hatalar (uyarılar sayılmaz)
class ErrorCount extends Logger:
	var total := 0
	var first := ""

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor: bool, type: int, _traces: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			total += 1
			if first.is_empty():
				first = "%s:%d %s %s" % [file, line, code, rationale]


var errors := ErrorCount.new()
var late := Late.new()
var world: SteppeTrial
var game: SteppeGame
var player: Player
var passed := 0
var failed := 0


func _ready() -> void:
	OS.add_logger(errors)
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
	_check_files()
	await _enter_from_menu("ilk giris")
	_check_scene()
	await _check_trial_keys()
	await _check_fire()
	await _check_tempo()
	await _check_pause_and_settings()
	await _check_death()
	await _check_end_and_again()
	await _check_end_and_menu()
	await _enter_from_menu("ikinci giris")
	await _check_abandon()
	_check("kayda hicbir sey yazilmadi", not FileAccess.file_exists(Meta.PATH))
	_check("hata satiri yok", errors.total == 0, errors.first)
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


func _until(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await _frames(1)
	return condition.call()


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(2)


## Ağaçtaki, süzgeçten geçen bütün düğümler
func _all(fits: Callable, from: Node = null, found: Array[Node] = []) -> Array[Node]:
	for child: Node in (from if from else get_tree().root).get_children():
		if fits.call(child):
			found.append(child)
		_all(fits, child, found)
	return found


func _switches() -> Array[Node]:
	return _all(func(node: Node) -> bool: return node is TrialSwitch and not node.is_queued_for_deletion())


func _panels() -> Array[Node]:
	return _all(func(node: Node) -> bool: return node is SettingsPanel and not node.is_queued_for_deletion())


## Sahnenin yüklediği her şey, yüklediklerinin yükledikleriyle
func _everything_under(path: String, seen: Dictionary[String, bool] = {}) -> Dictionary[String, bool]:
	for item: String in ResourceLoader.get_dependencies(path):
		var file := item.get_slice("::", 2) if item.contains("::") else item
		if not seen.has(file):
			seen[file] = true
			_everything_under(file, seen)
	return seen


func _end() -> SteppeEndScreen:
	return game.end_screen


func _pause() -> PauseMenu:
	return world.get_node(^"PauseMenu") as PauseMenu


## Odanın çıkışına koyar: oyuncu oradan kendi geçmiş gibi
func _walk_out() -> void:
	var exits := world.get_child(0).get_children().filter(func(node: Node) -> bool: return node is RoomExit)
	player.place_at((exits[0] as Node2D).global_position)
	await _frames(1)


# ---------------- Adımlar ----------------

func _check_files() -> void:
	var loaded := _everything_under(GAME)
	var old := loaded.keys().filter(func(file: String) -> bool: return OLD_PARTS.any(func(part: String) -> bool: return file.contains(part)))
	_check("yeni oyun eski bolumden hicbir sey yuklemez", old.is_empty(), old)
	_check("  bozkir denemesinin sahnesini miras alir", loaded.has(TRIAL), loaded.size())
	_check("eski bolum yerinde, acilabilir", ResourceLoader.exists(OLD_GAME) and not _everything_under(OLD_GAME).has(GAME))
	# Sert düşmanın ayarı ve takım kodu (data/trial, scripts/trial) eski bölümün de malı; sahne, bölüm ve kabuk değil
	var borrowed := _everything_under(OLD_GAME).keys().filter(func(file: String) -> bool:
		return file.contains("scenes/trial/") or file.contains("kul_bozkiri") or file.contains("steppe_trial") or file.contains("steppe_game"))
	_check("  eski bolum bozkirin sahnesini, bolumunu ve kabugunu yuklemez", borrowed.is_empty(), borrowed)


func _enter_from_menu(label: String) -> void:
	if get_tree().current_scene == null:
		get_tree().change_scene_to_file(MENU)
	await _until(func() -> bool: return get_tree().current_scene is MainMenu, 30)
	var menu := get_tree().current_scene as MainMenu
	_check("%s: menu Kul Bozkiri'ni acar, eski bolumun adi ve kaydi yazmaz" % label, menu != null and menu.game_scene == GAME and menu.subtitle == "Kül Bozkırı" and not menu.shows_progress, [menu.game_scene, menu.subtitle])
	await _key(KEY_ENTER)
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 60)
	world = get_tree().current_scene as SteppeTrial
	_check("%s: menuden bozkira girilir" % label, world != null and world.scene_file_path == GAME)
	game = world.get_node(^"Game") as SteppeGame
	player = world.player
	await _frames(5)
	_check("  ilk oda, dolu can, sifir kivilcim, oyun akiyor", world.current_index == 0 and player.health.is_full() and player.spark_count() == 0 and not get_tree().paused,
			[world.current_index, player.health.hp, player.spark_count()])


func _check_scene() -> void:
	_check("uc oda, her birinin dovusu ve gorunusu var", world.loader.level_count() == 3 and world.loader.ldtk_path == "res://levels/kul_bozkiri.ldtk"
			and world.loader.levels.all(func(level: Dictionary) -> bool: return world.fights.has(String(level["identifier"])) and world.loader.room_looks.has(String(level["identifier"]))),
			world.loader.level_count())
	_check("dovus, kirilma ve duvara tutunma kurulu", world.fight != null and world.smash != null and player.wall_hold != null)
	var hud := world.get_node(^"HUDLayer/HUD") as Hud
	_check("gosterge: Kara Iz cubugu ve Kut Ozu yok", not hud.shows_corruption and not hud.shows_essence)
	_check("olum hareketi tam oynar", is_equal_approx(player.respawn_delay, DEATH_TIME), player.respawn_delay)
	_check("oyun eski bolumun dunyasi degil", _all(func(node: Node) -> bool: return node is GameWorld or node is Hearth or node is ForestSpirit).is_empty())


## Denemenin tuşları: R (ilk odaya dön), Y ve F7 (güç), 8 (sert düşman) ana oyunda çalışmaz, yazıları da yok
func _check_trial_keys() -> void:
	await _frames(2)
	_check("denemenin tus yazisi yok", _switches().is_empty(), _switches().size())
	var labels := _all(func(node: Node) -> bool: return node is Label and (node as Label).is_visible_in_tree() and not (node as Label).text.is_empty() and not node.is_queued_for_deletion())
	_check("  ekrandaki tek yazi karar bekleyen tempo", labels.size() == 1 and labels[0] is TempoSwitch and (labels[0] as Label).text.begins_with("Tempo: ") and (labels[0] as Label).text.ends_with("[F8 / T]")
			and not (labels[0] as Label).text.contains("\n"), labels.map(func(label: Node) -> String: return (label as Label).text))
	var room := world.get_child(0)
	var seed_before := world.loader.run_seed
	var tough := get_tree().get_nodes_in_group(Kormos.GROUP).map(func(kormos: Node) -> bool: return (kormos as Kormos).tough != null)
	_check("dusmanlar sert: karar verildi, tusu yok", not tough.is_empty() and not tough.has(false), tough)
	player.place_at(Vector2(120, 240))
	player.add_sparks(4)
	await _frames(4)
	for code: Key in [KEY_R, KEY_Y, KEY_F7, KEY_8, KEY_0]:
		await _key(code)
	await _frames(4)
	var guarding := get_tree().get_nodes_in_group(Kormos.GROUP).filter(func(kormos: Node) -> bool: return (kormos as Kormos).guard != null)
	_check("menu oyununda 3. odada savunan gelir, 0 tusu bir sey yapmaz", world.tweaks.guards.is_on and world.fights["Steppe3_Climb"].waves[-1].guards == 1 and guarding.is_empty() and _all(func(node: Node) -> bool: return node is GuardSwitch).is_empty(), [world.tweaks.guards.is_on, guarding.size()])
	_check("R, Y, F7 ve 8 hicbir sey yapmaz", world.get_child(0) == room and world.loader.run_seed == seed_before and world.power_index == 0 and world.current_index == 0
			and absf(player.global_position.x - 120.0) < 1.0 and player.spark_count() == 4 and player.state == Player.State.MOVE
			and get_tree().get_nodes_in_group(Kormos.GROUP).map(func(kormos: Node) -> bool: return (kormos as Kormos).tough != null) == tough,
			[world.power_index, player.global_position, player.spark_count()])


## Ateşin dünyada bıraktıkları: iz, yanık, yelpaze, sıcak hava, tutuşmuş gövde
func _fire() -> Array[Node]:
	return _all(func(node: Node) -> bool:
		return node is FireTrail or node is GroundMark or node is FlameFan or node is HeatHaze or node is EnemyBurn or node is BurningBody, world)


func _worn() -> Array:
	return game.damga_slots.equipped().map(func(damga: Damga) -> StringName: return damga.id)


func _check_fire() -> void:
	_check("ates Damgalari bastan takili: dash ve kombo, agir vurus bos", _worn().size() == 2 and _worn().has(&"fire_dash") and _worn().has(&"fire_combo")
			and game.damga_slots.damga_in(Damga.Slot.HEAVY) == null, _worn())
	var dust := player.get_node(^"GroundDust") as GroundDust
	_check("  toz zeminin rengini biliyor", dust._earth.is_valid())
	Input.action_press(&"move_right")
	await _frames(6)
	Input.action_press(&"dash")
	await _frames(3)
	Input.action_release(&"dash")
	await _frames(30)
	Input.action_release(&"move_right")
	var trails := _fire().filter(func(node: Node) -> bool: return node is LivingTrail)
	var marks := _fire().filter(func(node: Node) -> bool: return node is GroundMark)
	_check("dash yerde yanan iz ve yanik birakir", trails.size() == 1 and marks.size() >= 1, [trails.size(), marks.size()])
	_check("  iz dunyada, ciragin arkasinda cizilir", not trails.is_empty() and trails[0].get_parent() == world and trails[0].get_index() < player.get_index())
	var foes := get_tree().get_nodes_in_group(Kormos.GROUP)
	var foe := foes[0] as Kormos if foes else null
	var before := foe.hp if foe else 0
	if foe:
		EnemyBurn.ignite(foe, game.damga_slots.damga_in(Damga.Slot.DASH).settings as FireSettings)
	_check("  yanik, bozkirin can olcegiyle sayilir: Kormos'ten bir vurusluk can", foe != null and before - foe.hp == roundi(FightPower.SCALE) and foe.tough != null, [before, foe.hp if foe else -1])
	world.load_room(0)
	await _frames(4)
	_check("oda degisince ates soner: iz, yanik, duman kalmaz", _fire().is_empty(), _fire().size())
	_check("  toz zeminin rengini unutmaz", dust._earth.is_valid())
	_check("  Damgalar takili kalir, kosu bitmis sayilmaz", _worn().size() == 2 and not _end().is_open() and world.current_index == 0)


func _check_tempo() -> void:
	var label := world.get_node(^"HUDLayer/TempoSwitch") as TempoSwitch
	var first := world.tempo_title()
	await _key(KEY_T)
	await _frames(3)
	_check("T tempoyu degistirir, yazi da degisir", world.tempo_index == 1 and world.tempo_title() != first and label.text.contains(world.tempo_title()), label.text)
	for i in world.tempos.size() - 1:
		await _key(KEY_F8)
		await _frames(3)
	_check("  F8 de: acilistaki tempoya donulur", world.tempo_index == 0 and label.text.contains(first), label.text)
	_check("  tempo degisince koşu bitmis sayilmaz", not _end().is_open() and not get_tree().paused)


func _check_pause_and_settings() -> void:
	await _frames(40)                    # ekran aydınlansın
	await _key(KEY_ESCAPE)
	_check("Esc oyunu duraklatir", get_tree().paused and _pause()._open)
	_check("  cikis uyarisi eski bolumun kivilcim tasima sozunu soylemez", not _pause()._carry_text().contains("%") and not _pause()._carry_text().is_empty(), _pause()._carry_text())
	var time := game.run_time
	await _frames(30)
	_check("  duraklatmada sure saymaz", is_equal_approx(game.run_time, time), game.run_time - time)
	await _key(KEY_S)
	await _key(KEY_ENTER)
	_check("  ayarlar acilir", _panels().size() == 1)
	await _key(KEY_ESCAPE)
	await _frames(2)
	_check("  ayarlardan duraklatmaya donulur", _panels().is_empty() and get_tree().paused and _pause()._open)
	await _key(KEY_ESCAPE)
	await _frames(3)
	_check("  Esc ile oyuna donulur", not get_tree().paused and not _pause()._open)
	await _frames(20)
	_check("  sure yeniden sayar", game.run_time > time, game.run_time - time)


## İkinci odada ölünce: ölüm hareketi oynar, koşu 1. odadan dolu canla ve sıfır kıvılcımla başlar
func _check_death() -> void:
	world.load_room(1)
	await _frames(10)
	player.add_sparks(7)
	var seed_before := world.loader.run_seed
	var signs := player.get_node(^"KeySigns") as KeySigns
	signs._has_leapt = true
	signs._met[KeySigns.Lesson.AXE] = 2
	_check("ikinci oda, kivilcim toplandi", world.current_index == 1 and player.spark_count() >= 7, player.spark_count())
	Input.action_press(&"dash")              # ölürken arkasında ateş yansın
	await _frames(3)
	Input.action_release(&"dash")
	await _frames(20)
	_check("  ikinci odada da dash ates birakir", not _fire().is_empty(), _fire().size())
	player.take_damage(99, player.global_position.x + 20.0)
	_check("olur", player.state == Player.State.DEAD)
	var ticks := 0
	while world.current_index != 0 and ticks < 400:
		ticks += 1
		await _frames(1)
	_check("olunce kosu ilk odadan baslar", world.current_index == 0 and world.loader.level_id(0) == "Steppe1_Fight", world.current_index)
	_check("  olum hareketi kesilmez: en az 1,3 sn", ticks >= int(DEATH_TIME * 60.0) - 2 and ticks < 300, "%.2f sn" % (ticks / 60.0))
	_check("  dolu can, sifir kivilcim, oyuncu ayakta", player.health.is_full() and player.spark_count() == 0 and player.state == Player.State.MOVE, [player.health.hp, player.spark_count(), player.state])
	_check("  sure sifirdan sayar", game.run_time < 0.2, game.run_time)
	await _frames(3)
	_check("  Damgalar takili kalir, eski kosunun atesi soner", _worn().size() == 2 and _fire().is_empty(), [_worn(), _fire().size()])
	_check("  sicrama nesneleri yeniden secilir", world.loader.run_seed != seed_before)
	_check("  ogrenilen tus isaretleri unutulmaz", signs._has_leapt and signs._met[KeySigns.Lesson.AXE] == 2)
	_check("  bitis ekrani acilmaz, oyun akar", not _end().is_open() and not get_tree().paused)
	await _frames(70)
	_check("  ekran aydinlanir", is_zero_approx(world.fade._rect.modulate.a), world.fade._rect.modulate.a)


## Son odanın çıkışından geçince bitiş ekranı; E ile baştan
func _check_end_and_again() -> void:
	for index in [1, 2]:
		world.load_room(index)
		await _frames(8)
	_check("son oda", world.current_index == 2)
	_check("  ara odalardan gecerken bitis ekrani acilmaz", not _end().is_open())
	player.add_sparks(5)
	player.take_damage(1, player.global_position.x + 20.0)
	await _frames(20)
	var time := game.run_time
	await _walk_out()
	await _until(func() -> bool: return _end().is_open(), 30)
	_check("son odanin cikisinda bitis ekrani acilir, oyun durur", _end().is_open() and get_tree().paused)
	_check("  sure ve toplanan kivilcim yazar", _end()._sparks == 5 and absf(_end()._time - time) < 0.5 and _end()._time > 1.0, [_end()._time, _end()._sparks])
	_check("  yazi eski bolumu anmaz", not _end().title.contains("Sisli") and not _end().note.contains("Kut Özü") and SteppeEndScreen.clock(75.4) == "1:15")
	await _key(KEY_SPACE)
	await _key(KEY_E)
	await _key(KEY_ESCAPE)
	_check("  ilk yarim saniye tus almaz: ziplayarak cikan ekrani atlamaz", _end().is_open() and not _end().takes_keys() and get_tree().current_scene == world and not _pause()._open)
	await _frames(70)
	_check("  karartma dururken de acilir: ekran gorunur, tus alir", is_zero_approx(world.fade._rect.modulate.a) and _end()._screen.is_visible_in_tree() and _end().takes_keys(), world.fade._rect.modulate.a)
	await _key(KEY_E)
	await _frames(4)
	_check("E ile bastan: ilk oda, dolu can, sifir kivilcim, sure sifir", not _end().is_open() and not get_tree().paused and world.current_index == 0 and player.health.is_full()
			and player.spark_count() == 0 and game.run_time < 0.3, [world.current_index, player.health.hp, player.spark_count(), game.run_time])
	_check("  duraklatma menusu acilmadi", not _pause()._open)


## Bitiş ekranından Esc ile ana menü
func _check_end_and_menu() -> void:
	world.load_room(2)
	await _frames(8)
	await _walk_out()
	await _until(func() -> bool: return _end().is_open(), 30)
	_check("ikinci bitis", _end().is_open())
	await _until(func() -> bool: return _end().takes_keys(), 60)
	await _key(KEY_ESCAPE)
	await _until(func() -> bool: return get_tree().current_scene is MainMenu, 60)
	_check("bitis ekranindan Esc ile ana menu, oyun akar", get_tree().current_scene is MainMenu and not get_tree().paused and is_equal_approx(Engine.time_scale, 1.0))
	world = null
	player = null


## Duraklatmadan ana menüye dönüş
func _check_abandon() -> void:
	await _frames(40)
	await _key(KEY_ESCAPE)
	await _key(KEY_S)
	await _key(KEY_S)
	await _key(KEY_ENTER)
	await _key(KEY_W)
	await _key(KEY_ENTER)
	await _until(func() -> bool: return get_tree().current_scene is MainMenu, 60)
	_check("duraklatmadan ana menuye donulur", get_tree().current_scene is MainMenu and not get_tree().paused)
