extends Node
## Oyunun döngüsünün filmi, oyun hızında: koşu → demir topla → öl → ev ocağı → örste ustalık → Damga taşı → karanlığa gir → yeni koşu.
## tools/film_gizli.ps1 ile çekilir (ayrı kullanıcı klasörü). -Ek "<dongu | ocak> [tohum]"
##   dongu: baştan sona; kayıt 9 demirle başlar (film kısa kalsın), ilk Körmös'ün demiriyle 10 olur
##   ocak:  yalnız ev ocağı; kayıt 12 demirle başlar
## Robot dalga inince savunmaz, düşmanlar öldürür; 25 saniyede ölmezse betik öldürür (kütükte "OLAY ... betikle olum").
## Olaylar kütüğe "OLAY kare ne" diye yazılır.

const SAFE_MARK := "kut_demo"
const HOME := "res://scenes/fireside/home_fireside.tscn"
const RUN := "res://scenes/trial/loop_steppe.tscn"
const REACH := 26.0                          ## Düşmana bu kadar yaklaşıp vurur
const BY := 14.0                             ## Durağın bu kadar soluna geçer

var _rules: FiresideRules
var _world: SteppeTrial
var _home: HomeFireside
var _player: Player
var _layer := CanvasLayer.new()
var _title := Label.new()


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	var mode: String = args[0] if args.size() > 0 else "dongu"
	seed(int(args[1]) if args.size() > 1 else 7)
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
	Meta.damgas_changed.connect(func() -> void: _note("Damgalar %s" % [Meta.damgas_worn]))
	if mode == "ocak":
		Meta.add_iron(12)
		await _open_home()
		await _use_home()
	else:
		Meta.add_iron(9)
		await _first_run()
		await _use_home()
		await _second_run()
	_let_go()
	print("SONUC %s demir %d ustalik %d damga %s sure %.1f" % [mode, Meta.iron, Meta.mastery, Meta.damgas_worn, Engine.get_process_frames() / 60.0])
	get_tree().quit()


func _note(what: String) -> void:
	print("OLAY %d %s" % [Engine.get_process_frames(), what])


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


func _let_go() -> void:
	for action: StringName in [&"move_left", &"move_right", &"jump", &"attack", &"dash", &"parry"]:
		Input.action_release(action)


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


## x'e koşar; önünde boşluk ya da duvar varsa zıplar (koşunun odaları için)
func _run_to(x: float, limit: int = 600) -> void:
	var jump := 0
	for i in limit:
		var off := x - _player.global_position.x
		if absf(off) < 3.0 and _player.is_on_floor():
			break
		var side := signf(off)
		Input.action_release(&"move_left" if side > 0.0 else &"move_right")
		Input.action_press(&"move_right" if side > 0.0 else &"move_left")
		if jump > 0:
			jump -= 1
			if jump == 0:
				Input.action_release(&"jump")
		elif _player.is_on_floor() and absf(off) > 12.0 and (_player.is_on_wall() or not _has_floor(side)):
			Input.action_press(&"jump")
			jump = 16
		await _frames(1)
	_let_go()
	await _frames(4)


func _has_floor(side: float) -> bool:
	var from := _player.global_position + Vector2(side * 10.0, -4.0)
	var ray := PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, 24.0), HitPath.SOLID)
	return not _player.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _face(side: float) -> void:
	if _player.facing != side:
		Input.action_press(&"move_right" if side > 0.0 else &"move_left")
		await _frames(2)
		_let_go()
		await _frames(3)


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


func _open_run() -> void:
	if not get_tree().current_scene is SteppeTrial:
		get_tree().change_scene_to_file(RUN)
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 240)
	_world = get_tree().current_scene as SteppeTrial
	_player = _world.player
	await _frames(20)


func _open_home() -> void:
	if not get_tree().current_scene is HomeFireside:
		get_tree().change_scene_to_file(HOME)
	await _until(func() -> bool: return get_tree().current_scene is HomeFireside, 600)
	_home = get_tree().current_scene as HomeFireside
	_player = _home.player
	await _frames(50)


## İlk Körmös'e yürür, ölene dek vurur; vuruş sayısını döndürür
func _kill_first() -> int:
	await _until(func() -> bool: return _world.fight != null and not _world.fight.living().is_empty(), 120)
	var kormos := _world.fight.living()[0]
	var hits := [0]
	var count := func(_step: AttackStep) -> void: hits[0] += 1
	_player.combat.hit_landed.connect(count)
	for round_index: int in 12:
		if not is_instance_valid(kormos) or kormos.dead:
			break
		var side := signf(kormos.global_position.x - _player.global_position.x)
		await _run_to(kormos.global_position.x - side * REACH, 300)
		if is_instance_valid(kormos) and not kormos.dead:
			await _face(signf(kormos.global_position.x - _player.global_position.x))
			await _combo(3)
	_player.combat.hit_landed.disconnect(count)
	return hits[0]


func _first_run() -> void:
	await _open_run()
	_say("Koşu · ustalık yok, eldeki 9 demir · ölen düşmandan demir düşer")
	var hits: int = await _kill_first()
	_say("Ustalıksız: Körmös %d isabette öldü · demiri düştü" % hits)
	await _until(func() -> bool: return Meta.iron >= 10, 240)
	await _frames(40)
	_say("10 demir oldu · ölünce demir kalır")
	Input.action_press(&"move_right")
	await _until(func() -> bool: return _world.fight.living().size() >= 2 or _player.global_position.x > 560.0, 600)
	_let_go()
	_say("Dalga indi · robot savunmaz, düşmanlar öldürür")
	if not await _until(func() -> bool: return _player.state == Player.State.DEAD, 1500):
		_note("betikle olum")                    # düşmanlar yetişemediyse film uzamasın
		_player.take_damage(99, _player.global_position.x + 20.0)
		await _until(func() -> bool: return _player.state == Player.State.DEAD, 120)
	_say("Öldün · Kor seni ocağa çeker")
	await _until(func() -> bool: return get_tree().current_scene is HomeFireside, 600)
	await _open_home()


func _use_home() -> void:
	_say("Ev ocağı · dolu can, demirin duruyor · menü yok, seçimler kılıçla")
	await _frames(80)
	var anvil := _home.fireside.get_node(^"Anvil") as FiresideAnvil
	await _walk_to(anvil.global_position.x + BY, -1.0)
	_say("Örs · üç vuruş: 10 demir gider, ustalık kalıcı")
	await _frames(50)
	await _combo(3)
	await _frames(100)
	var stone := _home.fireside.get_node(^"DashStone") as FiresideStone
	await _walk_to(stone.global_position.x + BY, -1.0)
	_say("Damga taşı (dash) · vur: çıkar, yine vur: tak · bedava")
	await _frames(50)
	await _swing()
	await _frames(70)
	await _swing()
	await _frames(70)
	var heavy := _home.fireside.get_node(^"HeavyStone") as FiresideStone
	await _walk_to(heavy.global_position.x + BY, -1.0)
	_say("Ağır vuruş taşı · Damgası daha bulunmadı: sönük")
	await _frames(40)
	await _swing()
	await _frames(60)
	_say("İniş · karanlığa gir, koşu başlar")
	Input.action_press(&"move_right")
	await _until(func() -> bool: return _player.global_position.x > _home.light_edge - 60.0, 600)
	Input.action_press(&"dash")
	await _frames(3)
	Input.action_release(&"dash")
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 600)
	_let_go()


func _second_run() -> void:
	await _open_run()
	_say("Yeni koşu · ustalık 1: aynı Körmös daha az vuruşta ölür")
	var hits: int = await _kill_first()
	_say("Ustalık 1: Körmös %d isabette öldü" % hits)
	await _frames(150)
