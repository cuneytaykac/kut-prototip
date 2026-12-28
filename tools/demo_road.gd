extends Node
## Menüden açılan oyunun baştan sona filmi, oyun hızında (tools/film_gizli.ps1, ayrı kullanıcı klasörü; kayıt boş başlar: ilk koşu):
## ana menü → ev ocağı → karanlığa yürüyüp iniş → iki bozkır odası → Oba 1 → ara ocak (ateşi kılıçla yakar) → Kurgan 1'de inenler
## gelince savunmayı bırakır, ölür → ev ocağında uyanış → örste ustalık (demiri yettiyse) → yeniden iniş.
## -Sahne res://tools/demo_road.tscn -Ek "<tohum>". Bozkır odalarını ParkurPlayer, obayı kusurlu oynatıcı, kurganı RoadPlayer oynar (hepsi usta); kesme yok.
## Olaylar kütüğe "OLAY sn ne" diye yazılır, sonda "SONUC ...". Savunmayı bıraktıktan 25 sn sonra ölmediyse betik öldürür ("betikle olum").
## Çıkış: 0 tamam, 1 süre doldu, 3 sıra bozuldu (erken ölüm ya da hiç ölmeme): o tohum filme uygun değil.
## Karışık koşunun baştan sona filmi (ölümsüz, sekiz oda): tools/demo_road_run (bu betiği miras alır).

const SAFE_MARK := "kut_demo"
const MENU := "res://scenes/main_menu.tscn"
const DEATH_ROOM := "Barrow1_Twins"
const BY := 14.0                             ## Durağın bu kadar yanına geçer
const LIMIT := 240 * 60
const DEATH_WAIT := 25 * 60
const ROOM_WORDS: Dictionary[String, String] = {   ## Odaya girince üstte yazan açıklama (filmin yazısı, oyunun değil)
	"Camp1_Pen": "Ağıl · domuzu barikata çektir",
	"Camp2_Alleys": "Çadır araları",
	"Camp3_Tower": "Gözcü kulesi · ok altında tırman, damdan dama in",
	"Camp4_Square": "Meydan · kalabalıkta domuzu barikata çektir",
	"Barrow1_Twins": "İki tümsek",
	"Barrow2_Roof": "Mezar tavanı · kapağı çakışla del",
	"Barrow3_Slope": "Üç katlı yamaç",
	"Barrow4_Great": "Büyük kurgan · tepeyi al, kapağı del, Baş Körmös'ün tepesine in",
	"Steppe_Boss": "Boss alanı (boss daha yok) · perdeyi çakışla kır",
}

var _world: SteppeTrial
var _game: SteppeGame
var _home: HomeFireside
var _player: Player
var _robot: FlawedPlayer
var _rules: FiresideRules
var _layer := CanvasLayer.new()
var _title := Label.new()
var _ticks := 0
var _number := 7
var _plays := false
var _died := false
var _gave_up := false
var _code := 0
var _dies := true                            ## DEATH_ROOM'da savunmayı bırakır (ilk koşunun filmi)
var _detours := false                        ## Odanın isteğe bağlı yolunu oynar (RoadPlayer.DETOURS: Kurgan 4'ün mezarı)


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _physics_process(_delta: float) -> void:
	_ticks += 1
	if _ticks > LIMIT:
		_finish(1)


func _play() -> void:
	_set_up()
	get_tree().change_scene_to_file(MENU)
	await _until(func() -> bool: return get_tree().current_scene is MainMenu, 600)
	_say("Ana menü")
	await _frames(110)
	await _key(KEY_ENTER)
	await _open_home("Ev ocağı · ateş yanıyor, burası güvenli")
	await _frames(150)
	_say("Karanlığa gir: iniş")
	await _descend()
	await _flow()
	_finish(_code)


## Menüden önce: tohum, üstteki yazı, olay kütüğü
func _set_up() -> void:
	var args := OS.get_cmdline_user_args()
	_number = int(args[0]) if args else 7
	seed(_number)
	process_mode = Node.PROCESS_MODE_ALWAYS
	reparent(get_tree().root)                    # sahne değişince betik silinmesin
	get_tree().current_scene = null
	_rules = load("res://data/fireside/fireside_rules.tres") as FiresideRules
	_layer.layer = 20
	get_tree().root.add_child(_layer)
	_title.position = Vector2(60.0, 30.0)
	_title.add_theme_font_size_override(&"font_size", 12)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 5)
	_layer.add_child(_title)
	Meta.iron_changed.connect(func(amount: int) -> void: _note("demir %d" % amount))
	Meta.mastery_changed.connect(func(level: int) -> void: _note("USTALIK %d" % level))
	Events.player_died.connect(func() -> void:
		_died = true
		_note("oldu"))


## İnişten sonrası: ilk koşu, ölüm, ev ocağı, ustalık, yeniden iniş
func _flow() -> void:
	await _first_run()
	await _use_home()
	await _second_run()


func _finish(code: int) -> void:
	_drop_robot()
	_let_go()
	print("SONUC cikis %d tohum %d demir %d ustalik %d sure %.1f" % [code, _number, Meta.iron, Meta.mastery, _ticks / 60.0])
	get_tree().quit(code)


func _note(what: String) -> void:
	print("OLAY %.1f %s" % [_ticks / 60.0, what])


func _say(text: String) -> void:
	_title.text = text
	_note(text)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _until(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await get_tree().physics_frame
	return condition.call()


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await get_tree().process_frame
		await get_tree().process_frame


func _let_go() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"attack", &"dash", &"parry"]:
		Input.action_release(action)


func _drop_robot() -> void:
	if _robot:
		_robot.let_go()
		_robot.queue_free()
		_robot = null


func _is_idle() -> bool:
	return _player.state == Player.State.MOVE and _player.combat.phase == PlayerCombat.Phase.NONE


## x'e yürür, sonra yüzünü face yönüne çevirir
func _walk_to(x: float, face: float = 1.0, limit: int = 600) -> void:
	for i in limit:
		var off := x - _player.global_position.x
		if absf(off) < 2.5:
			break
		Input.action_release(&"move_left" if off > 0.0 else &"move_right")
		Input.action_press(&"move_right" if off > 0.0 else &"move_left")
		await _frames(1)
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	await _frames(6)
	if _player.facing != face:
		Input.action_press(&"move_right" if face > 0.0 else &"move_left")
		await _frames(2)
		_let_go()
		await _frames(6)


func _swing() -> void:
	await _until(_is_idle, 90)
	Input.action_press(&"attack")
	await _frames(3)
	Input.action_release(&"attack")
	await _until(func() -> bool: return _player.combat.phase == PlayerCombat.Phase.ACTIVE, 30)
	await _until(_is_idle, 90)


## Kombonun sıradaki vuruşu: savuruş bitmeden basar
func _combo(count: int) -> void:
	for i in count:
		Input.action_press(&"attack")
		await _frames(3)
		Input.action_release(&"attack")
		await _until(func() -> bool: return _player.combat.phase == PlayerCombat.Phase.ACTIVE, 30)
		await _until(func() -> bool: return _player.combat.phase != PlayerCombat.Phase.ACTIVE, 30)
		await _frames(4)
	await _until(_is_idle, 90)


## Ev ocağı açılınca yazıyı hemen değiştirir: eski sahnenin yazısı yeni sahnenin üstünde kalmasın
func _open_home(text: String) -> void:
	await _until(func() -> bool: return get_tree().current_scene is HomeFireside, 600)
	_home = get_tree().current_scene as HomeFireside
	_player = _home.player
	_say(text)
	await _frames(50)


## Ev ocağında karanlığa yürür; koşunun sahnesi açılınca dünyayı tutar
func _descend() -> void:
	Input.action_press(&"move_right")
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 900)
	_let_go()
	_world = get_tree().current_scene as SteppeTrial
	_game = _world.get_node(^"Game") as SteppeGame
	_player = _world.player
	_note("yol: %s%s" % [" > ".join(_world.chain.order.map(func(room: RunRoom) -> String: return room.level)), "  (ogretme sirasi)" if _world.chain.teaching else ""])


func _first_run() -> void:
	_world.room_changed.connect(_on_room_changed)
	_caption_room()
	await _frames(70)
	_plays = true
	_take_room(_world.current_index)
	await _until(func() -> bool: return _died or (is_instance_valid(_game) and _game.end_screen.is_open()), LIMIT)
	_plays = false
	_drop_robot()
	_let_go()
	if not _died:
		_note("SIRA BOZULDU: olmeden bitis ekrani")
		_finish(3)
		return
	if not _gave_up:
		_note("SIRA BOZULDU: erken olum")
		_code = 3
	_say("Öldün · ev ocağında uyanırsın")
	await _open_home("Ev ocağı · dolu can · demirin duruyor: %d" % Meta.iron)


func _caption_room() -> void:
	var room := _world.chain.current()
	var words: String = ROOM_WORDS.get(room.level, "")
	_say("%d/%d · %s%s" % [_world.chain.place_of(_world.current_index) + 1, _world.chain.size(), _world.chain.title_of(room), "" if words.is_empty() else " · " + words])


func _on_room_changed(index: int) -> void:
	_let_go()
	_drop_robot()
	_caption_room()
	if _plays:
		_take_room.call_deferred(index)


## Oda kurulduktan iki kare sonra: taşlar ve zemin fizikte yerinde olsun
func _take_room(index: int) -> void:
	await _frames(2)
	if not _plays or not is_instance_valid(_world) or _world.current_index != index or _robot:
		return
	var room := _world.chain.current()
	var level := _world.loader.level_id(index)
	if room and room.kind == RunRoom.Kind.HEARTH:
		_use_road_fire(index)
		return
	if _world.fight == null and not RoadPlayer.knows(level):     # yolu bilinmeyen dövüşsüz oda: düz yürünür
		Input.action_press(&"move_right")
		return
	var steppe := index < ParkurPlayer.STONES.size()      # ana dosyanın üç bozkır odası: yolları ParkurPlayer'da
	var shows := RoadPlayer.SHOW.has(level)             # odanın dersini gösteren film yolu
	var detours := _detours and RoadPlayer.DETOURS.has(level)
	_robot = RoadPlayer.new() if RoadPlayer.knows(level) or shows else ParkurPlayer.new() if steppe else FlawedPlayer.new()
	_robot.world = _world
	_robot.random.seed = _number + index
	_robot.play_as("usta")
	add_child(_robot)
	_robot.process_mode = Node.PROCESS_MODE_PAUSABLE
	if detours:
		(_robot as RoadPlayer).detour(level)
	elif shows:
		(_robot as RoadPlayer).show(level)
	elif _robot is RoadPlayer:
		(_robot as RoadPlayer).take(level)
	elif steppe:
		(_robot as ParkurPlayer).follow(ParkurPlayer.STONES[index])
	if _world.smash and not _world.smash.watch.broke.is_connected(_on_broke):
		_world.smash.watch.broke.connect(_on_broke)
	if level == DEATH_ROOM and _dies:
		_give_up(index)


func _on_broke(thing: Node2D, blow: Blow) -> void:
	if thing is CrackedWall:
		_note("duvar kirildi: %s%s" % [Blow.Kind.keys()[blow.kind], ", domuzun kirdigi barikat" if (thing as CrackedWall).boar_breaks else ""])


## Ara ocak: ateşin yanına yürür, kılıçla yakar, biraz durur, çıkışa yürür
func _use_road_fire(index: int) -> void:
	var road := _world.get_node(^"RoadFireside") as RoadFireside
	await _until(func() -> bool: return road.fireside != null, 30)
	var site := road.fireside
	await _frames(50)
	_say("Ara ocak · ateş sönük: kılıçla yakılır")
	await _walk_to((site.get_node(^"Fire") as Node2D).global_position.x - BY, 1.0)
	await _frames(40)
	await _swing()
	_note("ates yandi mi: %s" % site.is_lit)
	_say("Ateş yandı · ışığın içi güvenli, örs ve taşlar uyandı")
	await _frames(140)
	_say("Yola devam")
	if _plays and _world.current_index == index:
		Input.action_press(&"move_right")


## Düzlüğe inenler: tümseklerin arasındaki düzlükte duran Körmösler
func _landers() -> int:
	if _world.fight == null:
		return 0
	return _world.fight.living().filter(func(enemy: Enemy) -> bool: return enemy is Kormos and enemy.global_position.x > 780.0 and enemy.global_position.x < 1060.0).size()


## Kurgan 1: düzlüğe inenler gelince savunmayı bırakır
func _give_up(index: int) -> void:
	await _until(func() -> bool: return _died or not is_instance_valid(_world) or _world.current_index != index or (_player.global_position.x > 800.0 and _landers() >= 2), LIMIT)
	if _died or not is_instance_valid(_world) or _world.current_index != index:
		return
	await _frames(30)
	_gave_up = true
	_drop_robot()
	_let_go()
	_say("Kurganlar · oynatıcı savunmayı bıraktı")
	if not await _until(func() -> bool: return _died, DEATH_WAIT):
		_note("betikle olum")
		_player.take_damage(99, _player.global_position.x + 20.0)


func _use_home() -> void:
	await _frames(120)
	var price := _rules.mastery_prices[Meta.mastery]
	var anvil := _home.fireside.get_node(^"Anvil") as Node2D
	await _walk_to(anvil.global_position.x + BY, -1.0)
	_say("Örs · üç vuruş: %d demir gider, ustalık kalıcı" % price if Meta.iron >= price else "Örs · demir yetmiyor: %d/%d" % [Meta.iron, price])
	await _frames(60)
	await _combo(3)
	await _frames(50)
	_say("Ustalık %d · kalan demir %d" % [Meta.mastery, Meta.iron])
	await _frames(130)
	_say("Karanlığa gir: yeni koşu")
	_died = false
	await _descend()


func _second_run() -> void:
	_say("Yeni koşu · ilk koşudan sonra odalar karışık gelir")
	await _frames(50)
	_robot = ParkurPlayer.new()
	_robot.world = _world
	_robot.random.seed = _number
	_robot.play_as("usta")
	add_child(_robot)
	(_robot as ParkurPlayer).follow(ParkurPlayer.STONES[0])
	await _until(func() -> bool: return _died, 400)
