extends Node
## Oyunun döngüsü, pencere açmaz: demir (düşme, toplama, sayaç, kayıt), ev ocağı (uyanış, duraklar, iniş), ustalık (örs, fiyat,
## kilit, güç), Damga taşları (takma, çıkarma, kayıt), ölünce ocağa dönüş, ara ocak (sönük başlar, kılıçla yanar).
## Koşu, deneme sahnesinde (scenes/trial/loop_steppe.tscn) sınanır: o sahne menü oyununu miras alır; RunLoop kancası 25 Aralık'tan beri
## menü oyununun kendi sahnesindedir (scenes/kul_bozkiri.tscn, Kodlama 2 bağladı).
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır; kayıt bulursa çıkar.
## godot --headless --fixed-fps 60 --path . res://tools/check_loop.tscn

const HOME := "res://scenes/fireside/home_fireside.tscn"
const RUN := "res://scenes/trial/loop_steppe.tscn"
const GAME := "res://scenes/kul_bozkiri.tscn"
const SITE := "res://scenes/fireside/fireside.tscn"
const RULES := "res://data/fireside/fireside_rules.tres"
const DEATH_TIME := 1.3
const KORMOS_HP := 42
const COMBO: Array[int] = [1, 1, 2]
const FLOOR := 240.0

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
var rules: FiresideRules
var home: HomeFireside
var world: SteppeTrial
var player: Player
var used: Array[FiresideStation] = []
var bought: Array[int] = []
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
	preload("res://scripts/ui/health_switch.gd")._kept_old = true   # bu denetim eski canın sayılarıyla (42 / 20); yeni canı check_health dener
	late.process_priority = 1000
	late.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(late)
	reparent(get_tree().root)           # sahne değişince betik silinmesin
	get_tree().current_scene = null
	rules = load(RULES) as FiresideRules
	_check_save()
	_check_mastery_rules()
	_check_damga_rules()
	await _check_first_run()
	await _check_home()
	await _check_anvil()
	await _check_stones()
	await _check_one_swing()
	await _check_pause()
	await _check_second_run()
	await _check_road_fire()
	await _check_iron_sources()
	_check_shell()
	_check("hata satiri yok", errors.total == 0, errors.first)
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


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


func _saved() -> Dictionary:
	if not FileAccess.file_exists(Meta.PATH):
		return {}
	return JSON.parse_string(FileAccess.get_file_as_string(Meta.PATH)) as Dictionary


func _is_idle() -> bool:
	return player.state == Player.State.MOVE and player.combat.phase == PlayerCombat.Phase.NONE


## Durağın soluna geçer, yüzünü ona döner
func _stand_by(station: Node2D, gap: float = 14.0) -> void:
	await _until(_is_idle, 90)
	player.place_at(Vector2(station.global_position.x - gap, FLOOR))
	Input.action_press(&"move_right")
	await _frames(2)
	Input.action_release(&"move_right")
	await _until(func() -> bool: return player.is_on_floor() and absf(player.velocity.x) < 1.0, 40)


## Bir savuruş; bitene dek bekler
func _swing() -> void:
	await _until(_is_idle, 90)
	Input.action_press(&"attack")
	await _frames(3)
	Input.action_release(&"attack")
	await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.ACTIVE, 30)
	await _until(_is_idle, 90)
	await _frames(2)


## Kombo yeniden birinci vuruştan başlasın
func _rest(seconds: float) -> void:
	await _frames(int(seconds * 60.0))


func _hits_to_kill(power: FightPower) -> int:
	var hp := KORMOS_HP
	var hits := 0
	while hp > 0 and hits < 30:
		hp -= roundi(COMBO[hits % COMBO.size()] * FightPower.SCALE * power.strength)
		hits += 1
	return hits


func _drops() -> Array[Node]:
	var list: Array[Node] = []
	_gather(get_tree().root, list)
	return list


func _gather(from: Node, list: Array[Node]) -> void:
	for child: Node in from.get_children():
		if child is IronDrop and not child.is_queued_for_deletion():
			list.append(child)
		_gather(child, list)


func _counter() -> IronCounter:
	var scene := get_tree().current_scene
	var layer := scene.get_node(^"HUDLayer")
	for child: Node in layer.get_children():
		if child is IronCounter:
			return child as IronCounter
	return null


func _worn_ids(slots: DamgaSlots) -> Array:
	var ids := slots.equipped().map(func(damga: Damga) -> String: return String(damga.id))
	ids.sort()
	return ids


# ---------------- Kayıt ve kurallar ----------------

func _check_save() -> void:
	_check("kayit: bos baslar (demir 0, ustalik 0, Damga yazilmamis), dosya yok", Meta.iron == 0 and Meta.mastery == 0 and not Meta.has_damgas and _saved().is_empty())
	var heard: Array[int] = []
	var listen := func(amount: int) -> void: heard.append(amount)
	Meta.iron_changed.connect(listen)
	Meta.add_iron(4)
	_check("  demir eklenir, haber verilir, dosyaya yazilir", Meta.iron == 4 and heard == [4] and int(_saved().get("iron", -1)) == 4, [Meta.iron, heard, _saved().get("iron")])
	_check("  yetmeyen demir harcanmaz", not Meta.spend_iron(5) and Meta.iron == 4)
	_check("  yeten demir harcanir", Meta.spend_iron(3) and Meta.iron == 1 and int(_saved().get("iron", -1)) == 1)
	_check("  Damga yazilmadikca dosyada Damga alani yok (baslangic takimi verilsin)", not _saved().has("damgas_found"))
	Meta.set_mastery(2)
	var one: Array[String] = ["fire_dash"]
	var none: Array[String] = []
	Meta.set_damgas(one, none)
	Meta.iron = 0
	Meta.mastery = 0
	Meta.damgas_found = []
	Meta.has_damgas = false
	Meta.load_data()
	_check("  dosyadan geri okunur: demir, ustalik, Damgalar", Meta.iron == 1 and Meta.mastery == 2 and Meta.has_damgas and Meta.damgas_found == ["fire_dash"] and Meta.damgas_worn.is_empty(),
			[Meta.iron, Meta.mastery, Meta.damgas_found, Meta.damgas_worn])
	Meta.reset_progress()
	_check("  ilerlemeyi sifirla hepsini siler", Meta.iron == 0 and Meta.mastery == 0 and not Meta.has_damgas and Meta.damgas_found.is_empty() and int(_saved().get("iron", -1)) == 0 and not _saved().has("damgas_found"))
	Meta.iron_changed.disconnect(listen)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Meta.PATH))


func _check_mastery_rules() -> void:
	_check("ustalik: 5 seviye, ilk fiyat 10, Kul Bozkiri bir seviye acar", rules.mastery_prices.size() == 5 and rules.mastery_prices[0] == 10 and rules.open_levels == 1, rules.mastery_prices)
	_check("  demirsiz alinmaz", Mastery.state(rules) == Mastery.State.POOR and not Mastery.buy(rules) and Meta.mastery == 0)
	Meta.iron = 9
	_check("  9 demirle de alinmaz", Mastery.state(rules) == Mastery.State.POOR and not Mastery.buy(rules) and Meta.iron == 9)
	Meta.iron = 13
	_check("  10 demirle alinir", Mastery.state(rules) == Mastery.State.READY)
	var start := Mastery.power(rules)
	_check("  ustaliksiz guc 1: Kormos tam komboyla olmez, 4 vurus", is_equal_approx(start.strength, 1.0) and _hits_to_kill(start) == 4, [start.strength, _hits_to_kill(start)])
	_check("  alininca demir gider, seviye artar", Mastery.buy(rules) and Meta.mastery == 1 and Meta.iron == 3, [Meta.mastery, Meta.iron])
	var better := Mastery.power(rules)
	_check("  ustalik 1 vurus sayisini degistirir: Kormos tek tam komboda, 3 vurus", better.strength > 1.2 and _hits_to_kill(better) == 3, [better.strength, _hits_to_kill(better)])
	Meta.iron = 500
	_check("  ikinci seviye kilitli: demir yetse de alinmaz (bolge basina bir)", Mastery.state(rules) == Mastery.State.LOCKED and not Mastery.buy(rules) and Meta.mastery == 1 and Meta.iron == 500)
	Meta.mastery = rules.mastery_prices.size()
	_check("  en yuksek seviyede 'tam'", Mastery.state(rules) == Mastery.State.FULL and Mastery.price(rules) == 0 and Mastery.power(rules) == better)
	Meta.reset_progress()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Meta.PATH))


func _check_damga_rules() -> void:
	var combo := DamgaShelf.worn(rules, Damga.Slot.COMBO)
	var dash := DamgaShelf.worn(rules, Damga.Slot.DASH)
	_check("Damga: ilk acilista ates kombo ve dash elde ve takili (bugunku oyun gibi)", combo != null and combo.id == &"fire_combo" and dash != null and dash.id == &"fire_dash", Meta.damgas_worn)
	_check("  agir vurusun Damgasi elde yok", DamgaShelf.found(rules, Damga.Slot.HEAVY).is_empty() and DamgaShelf.worn(rules, Damga.Slot.HEAVY) == null)
	_check("  baslangic takimi dosyaya kendiliginden yazilmaz", _saved().is_empty())
	_check("  tasin sirasi: takilidan sonra bos", DamgaShelf.next(rules, Damga.Slot.COMBO) == null)
	DamgaShelf.wear(rules, Damga.Slot.COMBO, null)
	_check("  cikarilir: kombo bos, dash yerinde, dosyada", DamgaShelf.worn(rules, Damga.Slot.COMBO) == null and DamgaShelf.worn(rules, Damga.Slot.DASH) == dash and _saved().get("damgas_worn") == ["fire_dash"],
			_saved().get("damgas_worn"))
	_check("  elde kalir (kalici), sirada yine o var", DamgaShelf.found(rules, Damga.Slot.COMBO) == [combo] and DamgaShelf.next(rules, Damga.Slot.COMBO) == combo)
	DamgaShelf.wear(rules, Damga.Slot.COMBO, combo)
	_check("  yeniden takilir", DamgaShelf.worn(rules, Damga.Slot.COMBO) == combo and DamgaShelf.worn(rules, Damga.Slot.DASH) == dash)
	Meta.reset_progress()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Meta.PATH))


# ---------------- Koşu: demir ve ölüm ----------------

func _enter_run(label: String) -> void:
	if not get_tree().current_scene is SteppeTrial:
		get_tree().change_scene_to_file(RUN)
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 120)
	world = get_tree().current_scene as SteppeTrial
	_check("%s: kosunun sahnesi acilir, kanca yerinde" % label, world != null and world.has_node(^"Loop") and world.get_node(^"Loop") is RunLoop)
	player = world.player
	await _frames(5)


func _first_enemy() -> Enemy:
	await _until(func() -> bool: return world.fight != null and not world.fight.living().is_empty(), 120)
	return world.fight.living()[0]


func _check_first_run() -> void:
	await _enter_run("ilk kosu")
	_check("  ilk oda, dolu can, deneme tuslari yok", world.current_index == 0 and player.health.is_full() and not world.has_node(^"HUDLayer/TrialSwitch"), world.current_index)
	_check("  ustaliksiz: guc 'Yeni geldin'", world.power_index == 0 and is_equal_approx(world.powers[world.power_index].strength, 1.0), world.power_title())
	_check("  Damgalar kayittan: ates kombo ve dash", _worn_ids(world.get_node(^"Damga") as DamgaSlots) == ["fire_combo", "fire_dash"], _worn_ids(world.get_node(^"Damga") as DamgaSlots))
	_check("  demir sayaci gostergede, 0", _counter() != null and _counter().amount == 0)
	var enemy := await _first_enemy()
	_check("  dusman ustaliksiz gucle hazirlandi", enemy is Kormos and enemy.max_hp == KORMOS_HP and is_equal_approx(enemy.damage_scale, FightPower.SCALE), [enemy.max_hp, enemy.damage_scale])
	for damage: int in COMBO:
		enemy.take_hit(HitData.create(damage, 1.0, 0.0, enemy.global_position.x - 10.0))
	_check("  tam kombo Kormos'u oldurmez (4. vurus gerekir)", not enemy.dead and enemy.hp == 2, enemy.hp)
	player.place_at(enemy.global_position + Vector2(-200.0, 0.0))    # uzakta: demir yerde beklesin
	await _frames(2)
	var spot := enemy.global_position
	enemy.take_hit(HitData.create(1, 1.0, 0.0, spot.x - 10.0))
	_check("  dorduncu vurusta olur", enemy.dead)
	await _frames(3)
	_check("  olen dusmandan demir duser: %d tane, onun yerinde" % rules.iron_per_enemy, _drops().size() == rules.iron_per_enemy and absf((_drops()[0] as Node2D).global_position.x - spot.x) < 24.0,
			[_drops().size()])
	await _frames(90)
	var drop := _drops()[0] as IronDrop if not _drops().is_empty() else null
	_check("  oyuncu uzaktayken yerde bekler, toplanmaz", drop != null and drop.is_on_floor() and Meta.iron == 0 and absf(drop.global_position.y - spot.y) < 12.0, [Meta.iron])
	player.place_at(Vector2(drop.global_position.x - 30.0, drop.global_position.y))
	await _until(func() -> bool: return Meta.iron > 0, 120)
	_check("  yaklasinca oyuncuya ucar, toplanir", Meta.iron == rules.iron_per_enemy and _drops().is_empty(), Meta.iron)
	_check("  sayac artar, kayda aninda yazilir", _counter().amount == Meta.iron and int(_saved().get("iron", -1)) == Meta.iron, [_counter().amount, _saved().get("iron")])
	# Toplanmayan demir odada kalır
	Meta.add_iron(11)                            # ustalığa yetecek kadar: 12
	var other := _kormos_scene().instantiate() as Enemy
	other.position = player.position + Vector2(260.0, 0.0)
	world.fight._admit(other)
	await _frames(3)
	other.take_hit(HitData.create(99, 1.0, 0.0, 0.0))
	await _frames(4)
	_check("  ikinci dusman da demir birakir", _drops().size() == rules.iron_per_enemy, _drops().size())
	world.load_room(1)
	await _frames(4)
	_check("  toplanmayan demir odasinda kalir: oda degisince gider, sayilmaz", _drops().is_empty() and Meta.iron == 12, [_drops().size(), Meta.iron])
	# Ölüm
	player.add_sparks(6)
	player.take_damage(99, player.global_position.x + 20.0)
	_check("olur", player.state == Player.State.DEAD)
	var ticks := 0
	while not get_tree().current_scene is HomeFireside and ticks < 400:
		ticks += 1
		await _frames(1)
	home = get_tree().current_scene as HomeFireside
	_check("olunce ev ocagi acilir (kosu 1. odadan baslamaz)", home != null and home.scene_file_path == HOME)
	_check("  olum hareketi kesilmez: en az 1,3 sn", ticks >= int(DEATH_TIME * 60.0) - 2 and ticks < 300, "%.2f sn" % (ticks / 60.0))
	_check("  demir kalir: 12, dosyada da", Meta.iron == 12 and int(_saved().get("iron", -1)) == 12, Meta.iron)


func _kormos_scene() -> PackedScene:
	return load("res://scenes/kormos.tscn") as PackedScene


# ---------------- Ev ocağı ----------------

func _station(node: String) -> FiresideStation:
	return home.fireside.get_node(node) as FiresideStation


func _check_home() -> void:
	player = home.player
	await _frames(20)
	_check("ev ocagi: atesin yaninda uyanilir, dolu can, sifir kivilcim, ayakta", absf(player.global_position.x - home.wake_x) < 4.0 and player.is_on_floor() and player.health.is_full() and player.spark_count() == 0
			and player.state == Player.State.MOVE, [player.global_position, player.health.hp, player.spark_count()])
	_check("  ates yaniyor (ev atesi sonmez), isik guvenli", home.fireside.is_lit and home.fireside.kind == Fireside.Kind.HOME and home.fireside.is_safe(player.global_position))
	_check("  duraklar: ates, ors, uc Damga tasi (kombo, agir vurus, dash)", home.fireside.stations().size() == 5 and (_station("ComboStone") as FiresideStone).slot == Damga.Slot.COMBO
			and (_station("HeavyStone") as FiresideStone).slot == Damga.Slot.HEAVY and (_station("DashStone") as FiresideStone).slot == Damga.Slot.DASH and _station("Anvil") is FiresideAnvil and _station("Fire") is FiresideFire)
	_check("  solda kalici isler, sagda inis", _station("Anvil").global_position.x < home.wake_x and _station("ComboStone").global_position.x < _station("Anvil").global_position.x and home.exit_x > home.wake_x)
	_check("  dusman yok", get_tree().get_nodes_in_group(Enemy.GROUP_ALL).is_empty())
	_check("  menu yok: secim kutusu, Totem secimi, eski Ocak agaci acilmaz", not get_tree().paused and _menus().is_empty(), _menus())
	_check("  Damgalar takili kalmis (kombo, dash)", _worn_ids(home.slots) == ["fire_combo", "fire_dash"], _worn_ids(home.slots))
	_check("  demir sayaci 12", _counter() != null and _counter().amount == 12)
	await _frames(70)
	_check("  ekran aydinlanir", is_zero_approx(home.fade._rect.modulate.a), home.fade._rect.modulate.a)
	_check("  uyanilan yerde hicbir duragin yazisi yok", home.fireside.stations().all(func(station: FiresideStation) -> bool: return not station.is_near))
	home.fireside.used.connect(func(station: FiresideStation) -> void: used.append(station))
	(_station("Anvil") as FiresideAnvil).bought.connect(func(level: int) -> void: bought.append(level))


func _menus() -> Array:
	var list: Array = []
	_gather_menus(get_tree().root, list)
	return list


func _gather_menus(from: Node, list: Array) -> void:
	for child: Node in from.get_children():
		if child is TotemChoice or child is HearthTree or child is Popup:
			list.append(child.name)
		_gather_menus(child, list)


func _check_anvil() -> void:
	var anvil := _station("Anvil") as FiresideAnvil
	Meta.spend_iron(5)                           # 7 demir: yetmiyor
	await _stand_by(anvil)
	await _frames(3)
	_check("ors: yaklasinca yazisi cikar, fiyati ve eldeki demiri soyler", anvil.is_near and anvil.line() == "Ustalık 1. 7 / 10 demir.", anvil.line())
	await _swing()
	_check("  demir yetmezken vurus bogul kalir: sayim yok, demir gitmez", used == [anvil] and anvil.count == 0 and Meta.iron == 7 and Meta.mastery == 0, [used.size(), anvil.count, Meta.iron])
	Meta.add_iron(5)                             # 12
	await _frames(2)
	_check("  demir yetince ors hazir", anvil.line() == "Ustalık 1. 10 demir. Örse 3 kez vur.", anvil.line())
	await _swing()
	await _swing()
	_check("  iki vurus: sayim 2, demir daha gitmedi", anvil.count == 2 and Meta.iron == 12 and Meta.mastery == 0, [anvil.count, Meta.iron])
	await _rest(rules.anvil_forget + 0.3)
	_check("  ara verilince sayim silinir, demir gitmez", anvil.count == 0 and Meta.iron == 12 and Meta.mastery == 0, [anvil.count, Meta.iron])
	await _stand_by(anvil)
	var from := player.global_position.x
	await _swing()
	await _swing()
	_check("  yeniden iki vurus", anvil.count == 2 and bought.is_empty(), anvil.count)
	await _swing()
	_check("  vuruslar oyuncuyu ileri tasir, ucu de orse deger", player.global_position.x > from + 8.0, player.global_position.x - from)
	_check("  ucuncu vurusta ustalik alinir: seviye 1, 10 demir gider", Meta.mastery == 1 and Meta.iron == 2 and bought == [1] and anvil.count == 0, [Meta.mastery, Meta.iron, bought])
	_check("  kayda yazilir (kalici)", int(_saved().get("mastery", -1)) == 1 and int(_saved().get("iron", -1)) == 2, [_saved().get("mastery"), _saved().get("iron")])
	_check("  Erlik'in sozu gorunur, sayac 2", anvil.line().begins_with("Yazıyorum.") and _counter().amount == 2, anvil.line())
	await _rest(rules.note_time + 0.2)
	_check("  sonra kilit yazisi: siradaki seviye boss'tan sonra", anvil.line() == "Ustalık 1 sende. " + rules.lock_line, anvil.line())
	Meta.add_iron(40)
	await _stand_by(anvil)
	await _swing()
	await _swing()
	await _swing()
	_check("  kilitliyken demir yetse de alinmaz", Meta.mastery == 1 and Meta.iron == 42 and bought == [1] and anvil.count == 0, [Meta.mastery, Meta.iron])
	Meta.spend_iron(40)


func _check_stones() -> void:
	var combo := _station("ComboStone") as FiresideStone
	var heavy := _station("HeavyStone") as FiresideStone
	var dash := _station("DashStone") as FiresideStone
	await _rest(0.6)
	used.clear()
	await _stand_by(combo)
	await _frames(3)
	_check("Damga tasi: yaklasinca takili olani soyler", combo.is_near and combo.line() == "Kombo: Ateş takılı. Vur, çıkar.", combo.line())
	await _swing()
	_check("  vurunca Damga cikar: kombo yuvasi bos, dash yerinde", home.slots.damga_in(Damga.Slot.COMBO) == null and home.slots.damga_in(Damga.Slot.DASH) != null and used == [combo], _worn_ids(home.slots))
	_check("  kayda yazilir, bedava (demir ayni)", _saved().get("damgas_worn") == ["fire_dash"] and Meta.iron == 2, [_saved().get("damgas_worn"), Meta.iron])
	_check("  yazi: bos, vurunca takilacak", combo.line() == "Kombo: boş. Vur, Ateş tak.", combo.line())
	await _rest(rules.stone_rest + 0.6)
	await _swing()
	_check("  yeniden vurunca takilir", home.slots.damga_in(Damga.Slot.COMBO) != null and home.slots.damga_in(Damga.Slot.COMBO).id == &"fire_combo" and (_saved().get("damgas_worn") as Array).has("fire_combo"),
			_worn_ids(home.slots))
	# Kombonun üç vuruşu art arda: taş 0,4 saniyede bir vuruş sayar
	await _rest(rules.stone_rest + 0.6)
	used.clear()
	var before := _worn_ids(home.slots)
	Input.action_press(&"attack")
	await _frames(3)
	Input.action_release(&"attack")
	await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.ACTIVE, 30)
	await _frames(2)
	combo.strike()                               # aynı anda ikinci vuruş
	_check("  0,4 saniyeden sik vurus sayilmaz", home.slots.damga_in(Damga.Slot.COMBO) == null and before == ["fire_combo", "fire_dash"], _worn_ids(home.slots))
	await _until(_is_idle, 90)
	await _rest(rules.stone_rest + 0.6)
	await _swing()
	_check("  bekleyince yine takilir", _worn_ids(home.slots) == ["fire_combo", "fire_dash"], _worn_ids(home.slots))
	await _rest(0.6)
	used.clear()
	await _stand_by(heavy)
	await _frames(3)
	_check("  agir vurus tasi: Damgasi yok, sonuk", heavy.is_near and heavy.line() == "Ağır vuruş. Damgası yok.", heavy.line())
	await _swing()
	_check("  vurunca hicbir sey degismez", used == [heavy] and home.slots.damga_in(Damga.Slot.HEAVY) == null and _worn_ids(home.slots) == ["fire_combo", "fire_dash"], _worn_ids(home.slots))
	await _rest(0.6)
	await _stand_by(dash)
	await _swing()
	_check("  dash tasi dash Damgasini cikarir, komboya dokunmaz", _worn_ids(home.slots) == ["fire_combo"] and _saved().get("damgas_worn") == ["fire_combo"], _worn_ids(home.slots))
	_check("  cikarilan Damga elde kalir", (_saved().get("damgas_found") as Array).size() == 2, _saved().get("damgas_found"))


## Kılıç iki taşa birden değerse yalnız kılıcın üstünde olduğu sayılır
func _check_one_swing() -> void:
	var combo := _station("ComboStone") as FiresideStone
	var heavy := _station("HeavyStone") as FiresideStone
	await _rest(rules.stone_rest + 0.6)
	await _until(_is_idle, 90)
	player.place_at(Vector2(combo.global_position.x + 6.0, FLOOR))   # kombo taşının dibinde, yüzü ağır vuruş taşına
	await _face_right()
	used.clear()
	var heard: Array[FiresideStation] = []
	var listen := func(station: FiresideStation) -> void: heard.append(station)
	combo.struck.connect(listen)
	heavy.struck.connect(listen)
	await _swing()
	_check("tek savurus iki tasin alanina da degdi (sinama gecerli)", heard.has(combo) and heard.has(heavy), heard.size())
	_check("  yalniz kilicin ustundeki durak sayildi: yuzun donuk oldugu agir vurus tasi", used == [heavy] and _worn_ids(home.slots) == ["fire_combo"], [used.size(), _worn_ids(home.slots)])
	combo.struck.disconnect(listen)
	heavy.struck.disconnect(listen)


func _check_pause() -> void:
	await _key(KEY_ESCAPE)
	_check("ev ocaginda Esc duraklatir", get_tree().paused)
	await _key(KEY_ESCAPE)
	await _frames(3)
	_check("  yeniden Esc: oyun akar", not get_tree().paused)


# ---------------- İkinci koşu: ustalık ve Damga gerçekten işliyor ----------------

func _check_second_run() -> void:
	await _until(_is_idle, 90)
	player.place_at(Vector2(home.light_edge - 30.0, FLOOR))
	Input.action_press(&"move_right")
	var has_left := await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 240)
	Input.action_release(&"move_right")
	_check("inis: karanliga yuruyunce kosu baslar", has_left)
	await _enter_run("ikinci kosu")
	_check("  ilk oda, dolu can", world.current_index == 0 and player.health.is_full())
	_check("  ustalik isliyor: guc 'Ustaligi aldin'", world.power_index == world.powers.find(Mastery.power(rules)) and world.powers[world.power_index].strength > 1.2, world.power_title())
	_check("  Damgalar ocakta secildigi gibi: ates kombo, dash yok", _worn_ids(world.get_node(^"Damga") as DamgaSlots) == ["fire_combo"], _worn_ids(world.get_node(^"Damga") as DamgaSlots))
	_check("  demir sayaci 2", _counter() != null and _counter().amount == 2)
	var enemy := await _first_enemy()
	_check("  dusmanin cani ayni, yedigi hasar buyudu", enemy.max_hp == KORMOS_HP and enemy.damage_scale > FightPower.SCALE * 1.2, [enemy.max_hp, enemy.damage_scale])
	for damage: int in COMBO:
		enemy.take_hit(HitData.create(damage, 1.0, 0.0, enemy.global_position.x - 10.0))
	_check("  tam kombo Kormos'u oldurur (ustaliksiz oldurmuyordu)", enemy.dead)
	await _until(func() -> bool: return not _drops().is_empty(), 10)
	player.place_at((_drops()[0] as Node2D).global_position + Vector2(-20.0, 0.0))
	await _until(func() -> bool: return Meta.iron == 3, 120)
	_check("  demir birikir: 3", Meta.iron == 3 and _counter().amount == 3, Meta.iron)
	player.take_damage(99, player.global_position.x + 20.0)
	await _until(func() -> bool: return get_tree().current_scene is HomeFireside, 400)
	home = get_tree().current_scene as HomeFireside
	_check("yine olunce yine ev ocagi", home != null)
	player = home.player
	await _frames(10)
	_check("  ustalik, demir ve Damgalar oldugu gibi", Meta.mastery == 1 and Meta.iron == 3 and _worn_ids(home.slots) == ["fire_combo"] and player.health.is_full(), [Meta.mastery, Meta.iron, _worn_ids(home.slots)])
	_check("  ors kilitli kalmis, dash tasi bos ama Damga elde", (_station("Anvil") as FiresideAnvil).line().begins_with("Ustalık 1 sende.") and (_station("DashStone") as FiresideStone).line() == "Dash: boş. Vur, Ateş tak.",
			(_station("DashStone") as FiresideStone).line())


# ---------------- Ara ocak: aynı parça, sönük başlar ----------------

func _check_road_fire() -> void:
	var road := (load(SITE) as PackedScene).instantiate() as Fireside
	road.kind = Fireside.Kind.ROAD
	road.position = Vector2(232.0, FLOOR - 400.0)        # evin ateşinden ayrı dursun diye havada bir kat
	var ground := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(480.0, 20.0)
	shape.shape = box
	shape.position = Vector2(8.0, 10.0)
	ground.add_child(shape)
	road.add_child(ground)
	home.add_child(road)
	road.setup(player, home.slots)
	var fire := road.get_node(^"Fire") as FiresideFire
	var anvil := road.get_node(^"Anvil") as FiresideAnvil
	var stone := road.get_node(^"DashStone") as FiresideStone
	var floor_y := road.position.y
	_check("ara ocak: ayni parca, sonuk baslar, isigi guvenli degil", not road.is_lit and not road.is_safe(road.global_position) and road.stations().size() == 5)
	var seen: Array[FiresideStation] = []
	road.used.connect(func(station: FiresideStation) -> void: seen.append(station))
	await _until(_is_idle, 90)
	player.place_at(Vector2(stone.global_position.x - 20.0, floor_y))
	await _face_right()
	await _swing()
	_check("  sonukken tasa vurmak hicbir sey yapmaz", seen.is_empty() and _worn_ids(home.slots) == ["fire_combo"], [seen.size(), _worn_ids(home.slots)])
	player.place_at(Vector2(fire.global_position.x - 20.0, floor_y))
	await _face_right()
	await _frames(3)
	_check("  sonuk atesin yazisi: kilicinla yak", fire.is_near and fire.line() == fire.dark_line, fire.line())
	var lights: Array[bool] = []
	road.lit.connect(func() -> void: lights.append(true))
	await _swing()
	_check("  atese vurunca yanar", road.is_lit and lights == [true] and seen == [fire], [road.is_lit, lights])
	_check("  isigin ici guvenli, disi degil", road.is_safe(road.global_position + Vector2(rules.light_radius - 4.0, 0.0)) and not road.is_safe(road.global_position + Vector2(rules.light_radius + 4.0, 0.0)))
	await _rest(0.6)
	player.place_at(Vector2(stone.global_position.x - 20.0, floor_y))
	await _face_right()
	await _swing()
	_check("  yaninca Damga burada da degisir (her ateste): dash takildi", _worn_ids(home.slots) == ["fire_combo", "fire_dash"] and (_saved().get("damgas_worn") as Array).size() == 2, _worn_ids(home.slots))
	_check("  ors burada da ayni kurali okur (ustalik her ateste)", anvil.line().begins_with("Ustalık 1 sende."), anvil.line())
	road.queue_free()
	await _frames(2)


func _face_right() -> void:
	Input.action_press(&"move_right")
	await _frames(2)
	Input.action_release(&"move_right")
	await _until(func() -> bool: return player.is_on_floor() and absf(player.velocity.x) < 1.0, 60)


# ---------------- Demirin kaynakları: geçici anahtar, elit ve boss, odaya konan yığın ----------------

const CACHE := "res://scenes/iron_cache.tscn"


func _sparks(from: Node = get_tree().root) -> int:
	var count := 0
	for child: Node in from.get_children():
		count += int(child is KutSpark and not child.is_queued_for_deletion()) + _sparks(child)
	return count


## Oyuncudan uzakta bir Körmös öldürür: [düşen demir, düşen kıvılcım]. Demiri yerden kaldırır
func _slain(groups: Array[StringName]) -> Array[int]:
	var enemy := _kormos_scene().instantiate() as Enemy
	enemy.position = player.position + Vector2(260.0, 0.0)
	for group: StringName in groups:
		enemy.add_to_group(group)
	world.fight._admit(enemy)
	await _frames(3)
	var sparks := _sparks()
	enemy.take_hit(HitData.create(999, 1.0, 0.0, 0.0))
	await _frames(4)
	var found: Array[int] = [_drops().size(), _sparks() - sparks]
	for drop: Node in _drops():
		drop.queue_free()
	await _frames(2)
	return found


func _check_iron_sources() -> void:
	await _enter_run("ucuncu kosu")
	for enemy: Enemy in world.fight.living():
		enemy.queue_free()
	await _frames(3)
	_check("demirin kaynaklari: gecici anahtar veride, acik", rules.temp_common_iron and rules.iron_by_group == {&"elite": 3, &"boss": 12} and rules.cache_iron == 3, rules.iron_by_group)
	var common := await _slain([])
	_check("  acikken siradan dusman %d demir" % rules.iron_per_enemy, common[0] == rules.iron_per_enemy, common)
	rules.temp_common_iron = false
	common = await _slain([])
	_check("  kapaliyken siradan dusman demir birakmaz, kivilcimini verir", common[0] == 0 and common[1] > 0, common)
	var elite := await _slain([&"elite"])
	var boss := await _slain([&"boss"])
	_check("  elit 3, boss 12 demir (dusmanin grubu)", elite[0] == 3 and boss[0] == 12, [elite[0], boss[0]])
	rules.temp_common_iron = true
	elite = await _slain([&"elite"])
	_check("  anahtar acikken elit yine 3: ustune eklenmez", elite[0] == 3, elite[0])
	# Odaya konan demir yığını
	_check("demir yigini odaya konabilir: LDtk varligi IronCache", world.loader.entity_scenes.has("IronCache") and (world.loader.entity_scenes["IronCache"] as PackedScene).resource_path == CACHE)
	var cache := (load(CACHE) as PackedScene).instantiate() as IronCache
	world.loader._fill_fields({"fieldInstances": [{"__identifier": "Amount", "__value": 4}]}, cache)
	_check("  LDtk alani Amount sayisini verir; bos birakilirsa %d" % rules.cache_iron, cache.iron() == 4 and (load(CACHE) as PackedScene).instantiate().call(&"iron") == rules.cache_iron, cache.iron())
	cache.amount = 0
	cache.position = player.position + Vector2(24.0, 0.0)
	world.fight.get_parent().add_child(cache)
	var broke: Array[IronCache] = []
	cache.broke.connect(func(which: IronCache) -> void: broke.append(which))
	await _face_right()
	var before := Meta.iron
	await _frames(30)
	_check("  dokunmakla acilmaz", cache.is_whole and Meta.iron == before)
	await _swing()
	_check("  kilicla vurunca kirilir", not cache.is_whole and broke == [cache])
	await _until(func() -> bool: return Meta.iron == before + rules.cache_iron and _drops().is_empty(), 240)
	_check("  %d demir sacar, toplaninca kayda yazilir" % rules.cache_iron, Meta.iron == before + rules.cache_iron and int(_saved().get("iron", -1)) == Meta.iron and _drops().is_empty(), Meta.iron - before)
	await _rest(0.6)
	await _swing()
	await _frames(40)
	_check("  kirilan yigin yeniden vermez", Meta.iron == before + rules.cache_iron and broke.size() == 1 and _drops().is_empty(), Meta.iron - before)


# ---------------- Kabuk: kanca menü oyununda (25 Aralık, Kodlama 2 bağladı) ----------------

func _everything_under(path: String, seen: Dictionary[String, bool] = {}) -> Dictionary[String, bool]:
	for item: String in ResourceLoader.get_dependencies(path):
		var file := item.get_slice("::", 2) if item.contains("::") else item
		if not seen.has(file):
			seen[file] = true
			_everything_under(file, seen)
	return seen


func _check_shell() -> void:
	var game := _everything_under(GAME)
	_check("kanca menu oyununun sahnesinde (kabuga baglandi): dongu, dusman demiri, ara ocagin atesi", game.has("res://scripts/fireside/run_loop.gd") and game.has("res://scenes/iron_drop.tscn") and game.has("res://scenes/fireside/fireside.tscn") and game.has("res://scripts/world/road_fireside.gd"))
	_check("  demir yigini oda varligidir: bozkirin her sahnesinde tanimli", game.has(CACHE) and game.has("res://scenes/iron_drop.tscn"))
	var run := _everything_under(RUN)
	_check("deneme sahnesi menu oyununu miras alir; kanca ondan gelir, kendi ikincisini koymaz", run.has(GAME) and run.has("res://scripts/fireside/run_loop.gd") and not Array(ResourceLoader.get_dependencies(RUN)).any(func(item: String) -> bool: return item.contains("run_loop")))
	var old := _everything_under(HOME).keys().filter(func(file: String) -> bool: return file.contains("hearth") or file.contains("game_world") or file.contains("chapter1"))
	_check("ev ocagi eski bolumden (eski Ocak, Ocak agaci) hicbir sey yuklemez", old.is_empty(), old)
