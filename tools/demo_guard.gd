extends Node
## Savunan Körmös'ün filmleri (kalıcı, tuşu yok): 3. odanın üst katı, oyun hızında. tools/film_gizli.ps1 ile çekilir.
## -Ek "<kombo | agir | arka | korleme | dalga> [tohum]"
##   dalga: 3. odanın son dalgası oyundaki gibi; savunan yandan iner, bir sekme, Q ile demir kırılır (inen baltayı Q ile karşılayan betik)
##   kombo: tam kombo, sekme, Q, demirin kırılması        agir: tuşu tutup ağır vuruşla kırma
##   arka: dash'le arkaya geçip kesme                     korleme: son dalganın tamamı, j j j Q'yu körlemesine basan (korleme0: savunan kapalı)
## İlk üçünde savunan tek başına konur (dalganın öteki ikisi yok); körlemede dalga kendi gelir. Olaylar kütüğe "OLAY kare ne" diye yazılır.

const SAFE_MARK := "kut_demo"
const ROOM := 2
const TOP := 144.0                           ## Üst katın zemini
const START := Vector2(720.0, TOP)
const FAR := 170.0
const LIMIT := 26 * 60

var _world: SteppeTrial
var _player: Player
var _rules: GuardRules
var _kormos: Kormos
var _title := Label.new()
var _landed := 0
var _turned := 0
var _hurts := 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	var mode: String = args[0] if args.size() > 0 else "kombo"
	seed(int(args[1]) if args.size() > 1 else 7)
	_world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(_world)
	_player = _world.player
	_rules = _world.tweaks.rules.guard
	if mode != "kapali":                         # kapali: veri ne diyorsa o (25 Aralık: savunan kapalı); ötekiler sahneye özel açar
		_world.tweaks.guards.is_on = mode != "korleme0"   # korleme0: aynı oyuncu, savunan kapalı (karşılaştırma)
	_title.position = Vector2(60.0, 16.0)
	_title.add_theme_font_size_override(&"font_size", 16)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	_world.get_node(^"HUDLayer").add_child(_title)
	_player.combat.hit_landed.connect(func(_step: AttackStep) -> void:
		_landed += 1
		_note("isabet %d (can %d)" % [_landed, _kormos.hp if is_instance_valid(_kormos) else -1]))
	_player.combat.hit_turned.connect(func(_hit: HitData) -> void:
		_turned += 1
		_note("SEKME %d" % _turned))
	_player.health.changed.connect(func(hp: int, _most: int) -> void:
		if hp < _player.health.max_hp:
			_hurts += 1
			_note("CAN GITTI (%d)" % hp))
	match mode:
		"kombo":
			await _film_combo()
		"agir":
			await _film_heavy()
		"arka":
			await _film_behind()
		"dalga":
			await _film_wave()
		"olum":
			await _film_death()
		"ates":
			await _film_fire()
		_:
			await _film_blind()
	_let_go()
	print("SONUC %s isabet %d sekme %d darbe %d sure %.1f" % [mode, _landed, _turned, _hurts, Engine.get_process_frames() / 60.0])
	get_tree().quit()


func _note(what: String) -> void:
	print("OLAY %d %s" % [Engine.get_process_frames(), what])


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


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)


func _gap() -> float:
	return _kormos.global_position.x - _player.global_position.x


## Düşmana gap kadar yaklaşır ya da ondan o kadar uzaklaşır
func _walk_to(gap: float, limit: int = 300) -> void:
	for i in limit:
		var off := absf(_gap()) - gap
		if absf(off) < 3.0 or not is_instance_valid(_kormos) or _kormos.dead:
			break
		var side := signf(_gap()) * signf(off)
		Input.action_release(&"move_left" if side > 0.0 else &"move_right")
		Input.action_press(&"move_right" if side > 0.0 else &"move_left")
		await _frames(1)
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	await _frames(1)
	if _player.facing != signf(_gap()):          # geri çekildiyse yüzünü düşmana döner
		await _tap(&"move_right" if _gap() > 0.0 else &"move_left")


## count isabet olana dek vurur
func _strike(count: int, limit: int = 150) -> void:
	var goal := _landed + count
	for i in limit:
		if _landed >= goal or _turned > 0 and count > 1 or not is_instance_valid(_kormos) or _kormos.dead:
			break
		Input.action_release(&"attack")
		if i % 3 == 0 and _landed < goal:
			Input.action_press(&"attack")
		await _frames(1)
	Input.action_release(&"attack")


## Üst katta, oyuncunun FAR kadar sağında tek savunan; öteki düşmanlar yok
func _lone(name: String) -> void:
	_title.text = name
	_world.load_room(ROOM)
	_world.fight.set_physics_process(false)
	await _frames(3)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_player.place_at(START)
	_player.facing = 1.0
	_kormos = (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	_kormos.stats = _world.fight._tempo.tuned(_kormos.stats)
	_world.fight._power.prepare(_kormos)
	_kormos.attack_gate = _world.fight._may_attack
	GuardTrial.arm(_kormos, _rules)
	_kormos.position = START + Vector2(FAR, 0.0)
	_world.fight._admit(_kormos)
	_kormos.guard.stance_changed.connect(func(up: bool) -> void: _note("durus " + ("ALDI" if up else "bitti")))
	_kormos.guard.iron_broke.connect(func(_direction: float) -> void: _note("DEMIR KIRILDI"))
	_kormos.state_changed.connect(func(state: Kormos.State) -> void:
		if state in [Kormos.State.RAISE, Kormos.State.STRIKE, Kormos.State.STAGGER]:
			_note("kormos " + Kormos.State.keys()[state] + (" (karsilik)" if _kormos.is_answering else "")))
	await _frames(40)
	_note("basla")


func _finish_off(seconds: float) -> void:
	for i in int(seconds * 60.0):
		if not is_instance_valid(_kormos) or _kormos.dead:
			_note("oldu")
			break
		Input.action_release(&"attack")
		if i % 3 == 0:
			Input.action_press(&"attack")
		await _frames(1)
	Input.action_release(&"attack")
	await _frames(50)


## Tam kombo, sekme, Q, demirin kırılması
func _film_combo() -> void:
	await _lone("Savunan Körmös  ·  tam kombo, sekme, Q, demir kırılır")
	await _walk_to(64.0)
	await _until(func() -> bool: return _kormos.state == Kormos.State.RAISE, 300)    # duruşu boşa geçer, gelir, baltasını kaldırır
	await _walk_to(50.0)
	await _until(func() -> bool: return _kormos.state == Kormos.State.STUCK, 120)
	_note("balta bosa indi")
	await _walk_to(28.0)
	await _strike(3)
	await _until(_kormos.guard.is_guarding, 30)
	await _frames(8)
	await _tap(&"attack")
	await _until(func() -> bool: return _turned > 0, 30)
	await _until(func() -> bool: return _kormos.hit_in() <= 0.1, 60)
	_note("Q")
	await _tap(&"parry")
	await _until(func() -> bool: return _kormos.guard.irons == 0, 40)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	await _finish_off(3.0)


## Demiri kırılmadan ölür: parça havada asılı kalmamalı. Son vuruş koddan, arkadan (duruşu bozar, demiri kırmaz)
func _film_death() -> void:
	await _lone("Savunan Körmös  ·  demiri kırılmadan ölür")
	await _walk_to(64.0)
	await _until(_kormos.guard.is_guarding, 200)
	await _frames(20)
	_kormos.hp = 1
	_note("son vurus")
	_kormos.take_hit(HitData.create(1, -1.0, 150.0, _kormos.global_position.x + 20.0))
	await _frames(170)


## Ateş Damgası yanarken parçanın görünüşü: yürürken, duruşta, balta kalkıkken
func _film_fire() -> void:
	await _lone("Savunan Körmös  ·  yanarken")
	var fire := load("res://data/damga/fire_heavy_settings.tres") as FireSettings
	EnemyBurn.ignite(_kormos, fire)
	_note("tutustu")
	await _walk_to(64.0)
	await _until(_kormos.guard.is_guarding, 200)
	await _frames(30)
	EnemyBurn.ignite(_kormos, fire)
	await _until(func() -> bool: return _kormos.state == Kormos.State.RAISE, 200)
	await _frames(12)


## Tuşu tutup ağır vuruşla kırma
func _film_heavy() -> void:
	await _lone("Savunan Körmös  ·  vuruş tuşunu bırakmayan: ağır vuruş demiri kırar")
	await _walk_to(28.0)
	await _until(_kormos.guard.is_guarding, 30)
	await _frames(10)
	_note("tus basildi, birakilmiyor")
	Input.action_press(&"attack")
	var margin := INF
	for i in 120:
		if _kormos.guard.irons == 0 or _player.state == Player.State.HURT:
			break
		margin = _kormos.hit_in()
		await _frames(1)
	_note("agir vurus geldi; karsilik baltasina kalan %.2f sn" % margin)
	Input.action_release(&"attack")
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	await _frames(20)
	await _finish_off(3.0)


## Dash'le arkaya geçip kesme
func _film_behind() -> void:
	await _lone("Savunan Körmös  ·  dash'le arkasına geçen: savunma yok, demir kalır")
	await _walk_to(44.0)
	await _until(_kormos.guard.is_guarding, 30)
	await _frames(10)
	Input.action_press(&"move_right")
	await _frames(1)
	await _tap(&"dash")
	Input.action_release(&"move_right")
	await _until(func() -> bool: return _player.state == Player.State.MOVE, 40)
	_note("arkasinda (aralik %.0f)" % _gap())
	await _tap(&"move_left")
	await _strike(2)
	_note("arkadan iki vurus isledi; demir %d, can %d" % [_kormos.guard.irons, _kormos.hp])
	Input.action_press(&"move_right")            # karşılık baltası gelmeden uzaklaşır
	await _frames(1)
	await _tap(&"dash")
	await _frames(24)
	Input.action_release(&"move_right")
	await _frames(80)


## Son dalganın tamamı; j j j Q'yu körlemesine basan
func _film_blind() -> void:
	_title.text = ("Savunan Körmös" if _world.tweaks.guards.is_on else "Savunan KAPALI") + "  ·  3. odanın son dalgası, j j j Q'yu körlemesine basan"
	_world.load_room(ROOM)
	await _frames(3)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_world.fight.made.connect(func(_wave: FightWave, group: Array[Enemy], _striker: Enemy) -> void:
		var armed := group.filter(func(enemy: Enemy) -> bool: return enemy is Kormos and (enemy as Kormos).guard != null)
		if armed.is_empty():
			return
		_kormos = armed[0] as Kormos
		_kormos.guard.stance_changed.connect(func(up: bool) -> void: _note("durus " + ("ALDI" if up else "bitti")))
		_kormos.guard.iron_broke.connect(func(_direction: float) -> void: _note("DEMIR KIRILDI")))
	_player.place_at(Vector2(800.0, TOP))
	await _until(func() -> bool: return not _world.fight.living().is_empty(), 240)
	_note("dalga geldi")
	var beat := 0
	for i in LIMIT:
		if _world.fight.is_over or _player.state == Player.State.DEAD or beat > 120 and _world.fight.living().is_empty():
			break
		var foes := _world.fight.living().filter(func(enemy: Enemy) -> bool: return absf(enemy.global_position.y - _player.global_position.y) < 40.0)
		foes.sort_custom(func(a: Enemy, b: Enemy) -> bool: return absf(a.global_position.x - _player.global_position.x) < absf(b.global_position.x - _player.global_position.x))
		_let_go()
		if not foes.is_empty():
			var off: float = (foes[0] as Enemy).global_position.x - _player.global_position.x
			if absf(off) > 30.0 or _player.facing != signf(off):
				Input.action_press(&"move_right" if off > 0.0 else &"move_left")
		var at := beat % 76                      # j j j Q: 0, 17, 34, 55. kare; 76 karede bir
		if at in [0, 1, 17, 18, 34, 35]:
			Input.action_press(&"attack")
		elif at in [55, 56]:
			Input.action_press(&"parry")
		beat += 1
		await _frames(1)
	_note("bitti: %s" % ("oyuncu oldu" if _player.state == Player.State.DEAD else ("dalga bitti, can %d" % _player.health.hp if _world.fight.living().is_empty() else "sure doldu")))
	_let_go()
	await _frames(40)


## 3. odanın son dalgası, oyundaki gibi: savunan yandan iner; betik ona yürür, duruşa vurur (seker), karşılık baltasını Q ile karşılar
func _film_wave() -> void:
	_title.text = ""                             # başlığı filmi dizen yazar: oyun ekranına sığmıyor
	_world.load_room(ROOM)
	await _frames(3)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	var came: Array[Enemy] = []
	_world.fight.made.connect(func(_wave: FightWave, group: Array[Enemy], striker: Enemy) -> void:
		came.assign([striker])
		for enemy: Enemy in group:
			if enemy is Kormos and (enemy as Kormos).guard != null:
				_kormos = enemy as Kormos
				_kormos.guard.stance_changed.connect(func(up: bool) -> void: _note("durus " + ("ALDI" if up else "bitti")))
				_kormos.guard.iron_broke.connect(func(_direction: float) -> void: _note("DEMIR KIRILDI"))
				_note("savunan %s yanda, %.0f birim" % ["on" if signf(enemy.position.x - _player.global_position.x) == _player.facing else "arka", absf(enemy.position.x - _player.global_position.x)]))
	_player.place_at(Vector2(800.0, TOP))
	_player.facing = 1.0
	await _until(func() -> bool: return not came.is_empty(), 240)
	_note("dalga geldi")
	var bounced := -1000
	var parried := -1000
	var turned := 0
	for i in 20 * 60:
		if _player.state == Player.State.DEAD or i > 120 and _world.fight.living().is_empty() and _world.fight.coming() == 0:
			break
		_let_go()
		if _turned > turned:
			turned = _turned
			bounced = i
		var foes: Array[Enemy] = _world.fight.living().filter(func(enemy: Enemy) -> bool: return absf(enemy.global_position.y - _player.global_position.y) < 40.0)
		var keeper := _kormos if is_instance_valid(_kormos) and not _kormos.dead and _kormos.is_inside_tree() else null
		var striker := came[0] as Kormos if is_instance_valid(came[0]) else null
		if striker and striker.falling_in < 0.35 and absf(striker.position.x - _player.global_position.x) < 40.0:
			Input.action_press(&"move_right" if keeper == null or keeper.position.x > _player.global_position.x else &"move_left")   # tepeye inenden dash'le çıkar
			Input.action_press(&"dash")
			await _frames(1)
			continue
		var due := foes.filter(func(enemy: Enemy) -> bool:
			var one := enemy as Kormos
			return one != null and one.state in [Kormos.State.RAISE, Kormos.State.HOLD] and one.hit_in() <= 0.3 and absf(one.global_position.x - _player.global_position.x) < 64.0)
		if not due.is_empty():                   # balta inecek: vurmayı keser, inerken bir kez Q
			due.sort_custom(func(a: Enemy, b: Enemy) -> bool: return (a as Kormos).hit_in() < (b as Kormos).hit_in())
			var side := signf(due[0].global_position.x - _player.global_position.x)
			if side != 0.0 and side != _player.facing:   # Q yalnız yüzü dönükken karşılar
				Input.action_press(&"move_right" if side > 0.0 else &"move_left")
			elif (due[0] as Kormos).hit_in() <= 0.08 and i - parried > 12:
				parried = i
				Input.action_press(&"parry")
				_note("Q")
			await _frames(1)
			continue
		var target: Enemy = keeper
		if target == null or not foes.has(target):
			foes.sort_custom(func(a: Enemy, b: Enemy) -> bool: return absf(a.global_position.x - _player.global_position.x) < absf(b.global_position.x - _player.global_position.x))
			target = foes[0] if not foes.is_empty() else null
		if target:
			var off := target.global_position.x - _player.global_position.x
			if absf(off) > 30.0 or _player.facing != signf(off):
				Input.action_press(&"move_right" if off > 0.0 else &"move_left")
			var waits := target == keeper and keeper.guard.irons > 0 and i - bounced < 50    # sekmeden sonra karşılık baltasını bekler
			if absf(off) < 40.0 and not waits and i % 3 == 0:
				Input.action_press(&"attack")
		await _frames(1)
	_note("bitti: %s" % ("oyuncu oldu" if _player.state == Player.State.DEAD else ("dalga bitti, can %d" % _player.health.hp if _world.fight.living().is_empty() else "sure doldu")))
	_let_go()
	await _frames(40)
