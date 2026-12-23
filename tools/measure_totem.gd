extends "res://tools/measure_rooms.gd"
## Totem'lerin ölçümü (pencere açmaz): test odasının F7 dövüşü (üç Körmös, bir domuz), aynı robot, aynı tohum.
## godot --headless --fixed-fps 60 --path . res://tools/measure_totem.tscn -- <yok|yel|ors|ikisi> <kacan|karsilayan|yel|yel_kombo|ors|sinir> <yok|dash|kombo|hepsi> [deneme] [dolum]
## Oyun biçimi: kacan ve karsilayan her fırsatta vurur; yel her isabetten sonra dash atar, içinden geçip vurur;
## yel_kombo kaçar ve yalnız kombonun son vuruşunu dash ile keser; ors parry yapar, yalnız açıktaki düşmana vurur.
## sinir: dövüş değil, üst sınır: kıpırdamayan tek düşmanda hatasız dash, vur döngüsü, 20 sn.
## Son sözcük takılı ateş Damgası; dolum: Yel Adımı kaç isabette bir doldursun. APPDATA yolunda kut_demo olmalı.

const MODES: Array[String] = ["yok", "yel", "ors", "ikisi"]
const FIRES: Array[String] = ["hepsi", "dash", "kombo"]   ## DamgaSwitch.MODES sırası

var _room: Node
var _safe := {"dash": 0.0, "parry": 0.0, "darbe sonrasi": 0.0}   ## Dokunulmaz geçen süre
var _fought := 0.0                           ## Dövüş süresi
var _shots := {"dash": 0, "parry": 0, "tek vurus": 0, "kombo sonu": 0, "agir": 0, "acikta": 0, "isabet": 0}
var _was_phase := PlayerCombat.Phase.NONE


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	_room = (load("res://scenes/test_room.tscn") as PackedScene).instantiate()
	add_child(_room)
	player = _room.get_node("Player") as Player
	await _frames(5)
	player.dash.double_tap_dash = false         # robotun kesik kesik bastığı yön tuşu dash sayılmasın
	style = "karsilayan" if args[1] in ["karsilayan", "ors"] else "kacan"
	var way := args[1]
	var totems := _room.get_node("Totem/Layer/Switch") as TotemSwitch
	if args.size() > 4:
		var rules := (totems.totems[0].settings as WindStepRules).duplicate() as WindStepRules
		rules.hits = int(args[4])
		totems.totems[0].settings = rules
	totems.choose(MODES.find(args[0]))
	_anvil = args[0] in ["ors", "ikisi"]
	if args[2] != "yok":
		var fire := _room.get_node("Damga/Layer/Switch") as DamgaSwitch
		fire._on = true
		fire.mode = FIRES.find(args[2])
		fire._apply()
	player.health.changed.connect(func(hp: int, _max: int) -> void:
		if hp < _last_hp:
			_hurt_count += 1
			_note_hurt()
		_fallen = _fallen or hp <= 0
		_last_hp = hp)
	player.dash.started.connect(func() -> void: _shots["dash"] += 1)
	player.parry.clashed.connect(func(_c: Vector2, _f: float, _s: ParrySettings) -> void: _shots["parry"] += 1)
	player.combat.hit_aimed.connect(func(target: Hurtbox, _hit: HitData) -> void:
		_shots["isabet"] += 1
		_shots["acikta"] += int((target.get_parent() as Enemy).is_open()))
	if way == "sinir":
		await _measure_limit(args)
		get_tree().quit()
		return
	var count := int(args[3]) if args.size() > 3 else 20
	for attempt in count:
		seed(900 + attempt)
		await _round(way)
	var line := ""
	for key: String in ["sure", "darbe", "olum", "bitmeyen", "darbesiz"]:
		line += "%s %.2f  " % [key, _sums[key] / float(count)]
	line += "| "
	for key: String in _shots:
		line += "%s %.2f  " % [key, _shots[key] / float(count)]
	line += "| dokunulmaz %%: "
	for key: String in _safe:
		line += "%s %.1f  " % [key, 100.0 * _safe[key] / _fought]
	print("TOTEM %s robot %s ates %s%s (%d)  %s" % [args[0], way, args[2], " dolum %s" % args[4] if args.size() > 4 else "", count, line])
	print("  darbeler: ", _causes)
	get_tree().quit()


func _alive() -> Array[Enemy]:
	var found: Array[Enemy] = []
	for node: Node in _room.get_children():
		if node is Enemy and not (node as Enemy).dead and not node.is_queued_for_deletion():
			found.append(node as Enemy)
	return found


## Darbe nereden geldi: vuran düşman, robotun ona hazırlığı ve o anki işi
func _note_hurt() -> void:
	var cause := "?"
	for enemy: Enemy in _alive():
		if (enemy is Kormos and enemy.get("state") == Kormos.State.STRIKE) or (enemy is Boar and enemy.get("state") == Boar.State.RUN):
			var plan: float = _seen.get(enemy, NAN)
			var why := "plan yok" if is_nan(plan) else ("gormedi" if plan == INF else ("karsilik verdi" if plan < 0.0 else "gec kaldi"))
			cause = "%s, %s, robot %s, dash %s" % [(enemy.get_script() as Script).get_global_name(), why, Player.State.keys()[player.state], "dolu" if player.dash.is_full() else "bos"]
	_causes[cause] = _causes.get(cause, 0) + 1


func _physics_process(delta: float) -> void:
	super(delta)
	if player == null or not player.is_node_ready() or not _counting:
		return
	_fought += delta
	if player.state == Player.State.DASH:
		_safe["dash"] += delta
	elif player.parry.is_protected():
		_safe["parry"] += delta
	elif player.is_invulnerable():
		_safe["darbe sonrasi"] += delta
	var combat := player.combat
	if combat.phase == PlayerCombat.Phase.STARTUP and _was_phase != PlayerCombat.Phase.STARTUP:
		match combat.move:
			PlayerCombat.Move.HEAVY:
				_shots["agir"] += 1
			PlayerCombat.Move.COMBO:
				_shots["kombo sonu" if combat._index == 2 else "tek vurus"] += 1
	_was_phase = combat.phase


var _counting := false
var _anvil := false
var _aim: Variant                            ## Son vuruşa kalktığı düşman
var _seen := {}                              ## Düşman → son hamlesine verdiği karşılık (hamle inerken _plans silinir)


func _round(way: String) -> void:
	_let_go()
	_plans.clear()
	_turned = true
	_next_hit = 0
	_next_dash = 0
	while player.state == Player.State.DEAD or player.parry.frozen:
		await _frames(1)
	player.state = Player.State.MOVE
	var switch := _room.get_node("HUDLayer/EnemySwitch") as EnemySwitch
	switch._build(switch.fight)
	player.combat.end(false)
	player.dash._cooldown_timer = 0.0
	player._iframe_timer = 0.0
	for enemy: Enemy in _alive():
		enemy.global_position.x += randf_range(-10.0, 10.0)
	await _frames(randi_range(5, 40))
	_fallen = false
	_hurt_count = 0
	_last_hp = player.health.hp
	var began := clock
	_counting = true
	while clock - began < LIMIT and not _fallen and not _alive().is_empty():
		match way:
			"yel":
				_fight_wind(false)
			"yel_kombo":
				_fight_wind(true)
			"ors":
				_fight_anvil()
			_:
				_fight()
		if _keys.get(&"attack", 0) > ticks + 10 and (not is_instance_valid(_aim) or _aim.dead):
			_drop(&"attack")                 # basılı tuttuğu düşman öldü
			_next_hit = ticks + 8
		_lift()
		for enemy: Enemy in _alive():
			if _plans.has(enemy):
				_seen[enemy] = _plans[enemy]
			elif enemy.get("state") == Kormos.State.WALK:
				_seen.erase(enemy)
		await _frames(1)
	_counting = false
	_sums["sure"] += clock - began
	_sums["darbe"] += _hurt_count
	_sums["olum"] += int(_fallen)
	_sums["bitmeyen"] += int(clock - began >= LIMIT)
	_sums["darbesiz"] += int(_hurt_count == 0)
	if clock - began >= LIMIT:
		print("    BITMEDI: robot %s, kalan %s" % [player.global_position, _alive().map(func(e: Enemy) -> Array: return [e.name, e.global_position, e.hp])])
	_let_go()
	await _frames(20)


## İnsan eli: iki dash basışı arası en az 0,2 sn. Dash dolmadıysa basış boşa gider
func _dash_to(direction: StringName) -> void:
	super(direction)
	if _next_dash > ticks + 12:
		_next_dash = ticks + 12


## Bütün biçimlerde aynı dikkat: karşılık vereceği hamle yakınsa yeni vuruşa başlamaz (vuruş 0,2 sn kesilemez)
func _expects() -> bool:
	for enemy: Enemy in _alive():
		var plan: float = _plans.get(enemy, NAN)
		if plan == INF:
			continue                         # görmedi
		var gap := absf(enemy.global_position.x - player.global_position.x)
		var toward := (enemy.global_position.x - player.global_position.x) * float(enemy.get("facing")) < 0.0
		if enemy is Boar and toward and (enemy.get("state") in [Boar.State.HOLD, Boar.State.RUN] or (enemy.get("state") == Boar.State.PAW and enemy.get("_timer") < 0.25)):
			return true
		if enemy is Kormos and toward and plan >= 0.0 and gap < 48.0 and (enemy as Kormos)._swing_time() > plan - 0.2:
			return true
	return false


## Domuz dibindeyken koşusunu bekleyemez: donmasının sonunda karşılık verir
func _answers(enemy: Enemy) -> bool:
	if enemy is Boar and enemy.get("state") == Boar.State.HOLD and absf(enemy.global_position.x - player.global_position.x) < 60.0:
		if not _plans.has(enemy):
			_plans[enemy] = INF if randf() < SLIP else 1.0
		if _plans[enemy] == 1.0 and enemy.get("_timer") < 0.05 and (style == "karsilayan" or ticks >= _next_dash):
			_plans[enemy] = -1.0
			return true
		return false
	if enemy is Boar and enemy.get("state") == Boar.State.RUN and _plans.get(enemy, INF) == 1.0:
		_plans[enemy] = 200.0                # donarken veremedi: hemen
	return super(enemy)


## x'te inen ya da inmek üzere olan balta var mı
func _under_axe(x: float) -> bool:
	return _alive().any(func(enemy: Enemy) -> bool:
		var gap := (x - enemy.global_position.x) * float(enemy.get("facing"))
		return enemy is Kormos and enemy.get("state") in [Kormos.State.RAISE, Kormos.State.HOLD, Kormos.State.STRIKE] and (enemy as Kormos)._swing_time() > 0.25 and gap > 0.0 and gap < 50.0)


func _mash(x: float, stunned: bool) -> void:
	if not _expects():
		super(x, stunned and not _anvil)     # Örs'te üç basış, basılı tutmaktan iyidir
		_aim = _nearest()


func _walk(x: float) -> void:
	var step := signf(x - player.global_position.x) * 12.0
	if _under_axe(player.global_position.x + step) and not _under_axe(player.global_position.x):
		_drop(_toward(x))
		return
	super(x)


## Dash içinden geçirir, dönüp vurur, isabetten sonra ilk fırsatta yine dash. Tuşlar hep zamanında
func _measure_limit(args: PackedStringArray) -> void:
	for enemy: Enemy in _alive():
		enemy.free()
	var enemy := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Enemy
	enemy.position = Vector2(930.0, 238.0)
	enemy.max_hp = 9999
	_room.add_child(enemy)
	enemy.set_physics_process(false)
	player.place_at(Vector2(894.0, 238.0))
	await _frames(20)
	var began := clock
	_counting = true
	while clock - began < 20.0:
		if player.state == Player.State.DASH:
			if player.dash._timer < 0.1:
				_push(_toward(enemy.global_position.x), 4)
				player.combat._buffer_timer = 0.1
		elif player.state == Player.State.MOVE or player.combat.in_recovery():
			if player.dash.is_full():
				_push(_toward(enemy.global_position.x), 4)
				player.dash._buffer_timer = 0.05
			elif player.combat.in_recovery() or not player.combat.is_attacking():
				_push(_toward(enemy.global_position.x), 2)
				player.combat._buffer_timer = 0.1
		_lift()
		await _frames(1)
	_counting = false
	print("TOTEM SINIR %s ates %s: saniyede %.2f hasar, %.2f dash; dokunulmaz %%%.0f" % [args[0], args[2], (9999 - enemy.hp) / 20.0, _shots["dash"] / 20.0, 100.0 * _safe["dash"] / _fought])


func _nearest() -> Enemy:
	var near: Enemy = null
	for enemy: Enemy in _alive():
		if near == null or absf(enemy.global_position.x - player.global_position.x) < absf(near.global_position.x - player.global_position.x):
			near = enemy
	return near


## Yel Adımı'nın oyunu: vuruş değer değmez dash; içinden geçip dönerek vurur. Dash dolmadıysa sıradan oynar
func _fight_wind(last_only: bool) -> void:
	var near := _nearest()
	if _strike_after_dash(near.global_position.x):
		return
	var gap := absf(near.global_position.x - player.global_position.x)
	if player.dash.is_full() and ticks >= _next_dash and gap < 44.0 and player.combat.in_recovery() and not player.combat._hit_targets.is_empty() and (not last_only or player.combat._index == 2) and not _under_axe(player.global_position.x + 72.0 * signf(near.global_position.x - player.global_position.x)):
		_drop(&"attack")
		_dash_to(_toward(near.global_position.x))
		return
	_fight()


## Örs'ün oyunu: açık yoksa vurmaz, yaklaşır, bekler ve karşılar. Açık varsa ona gider, üç kez basar
func _fight_anvil() -> void:
	for enemy: Enemy in _alive():
		if _answers(enemy):
			_drop(&"attack")
			_push(_toward(enemy.global_position.x), 2)
			_push(&"parry", 3)
			return
	var open: Enemy = null
	for enemy: Enemy in _alive():
		var gap := absf(enemy.global_position.x - player.global_position.x)
		if enemy.is_open() and enemy.open_left() > 0.15 + maxf(gap - 30.0, 0.0) / 130.0 and (open == null or gap < absf(open.global_position.x - player.global_position.x)):
			open = enemy
	var near := open if open else _nearest()
	var gap := absf(near.global_position.x - player.global_position.x)
	if player.combat.is_attacking() and not player.combat.in_recovery():
		return
	if open:
		if gap > 30.0:
			if not player.combat.is_attacking():
				_walk(near.global_position.x)
		else:
			_mash(near.global_position.x, false)
	elif gap > 40.0:
		_walk(near.global_position.x)
