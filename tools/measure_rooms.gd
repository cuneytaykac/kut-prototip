extends "res://tools/demo_gameplay.gd"
## Ana oyunun dövüş odalarını ve boss'u robotla ölçer (pencere açmaz): süre, alınan darbe, ölüm. Aynı robot, aynı tohum.
## godot --headless --fixed-fps 60 --path . res://tools/measure_rooms.tscn -- <oda adının başı | pencere> <kacan|karsilayan|sokulan|israrci|acemi|siradan|usta> [deneme sayısı]
## Son üçü bozkırı ölçen oynatıcıdır (FlawedMainPlayer), yalnız odalarda. KUT_SERT="is_on=false": yumuşak düşman
## APPDATA yolunda kut_demo olmalı. Can ve hasar oyundaki gibidir; oda, bütün düşmanlar ölünce biter, boss katmanı kırılınca.

const LIMIT := 90.0                          ## Bu sürede bitmeyen deneme (oyun süresi, sn)
const SLIP := 0.15                           ## Robot hamlelerin bu kadarını görmez: insan gibi arada darbe yesin
const BOSS_HALF := 24.0
const SHADE_NEAR := 27.0                      ## Gölge dokununca yakar: bundan yakınına girilmez
const LEAVE := 0.5                           ## Boss'un açığı bitmeden bu kadar önce çekilir (sn)

var clock := 0.0                             ## Oyun süresi: duraksama sayılmaz
var ticks := 0
var style := ""
var _keys: Dictionary[StringName, int] = {}  ## Tuş → bırakılacağı kare
var _plans := {}                             ## Düşman → bu hamlesine verilecek karşılık
var _next_hit := 0
var _next_dash := 0
var _turned := true
var _fallen := false
var _hurt_count := 0
var _attempts := 0
var _last_hp := 0
var _causes := {}                            ## Darbe hangi durumda geldi → kaç kez
var _sums := {"sure": 0.0, "darbe": 0, "olum": 0, "bitmeyen": 0, "darbesiz": 0, "isabet": 0, "agir": 0, "dash": 0, "parry": 0, "acik": 0, "acikta hasar": 0}
var robot: FlawedMainPlayer                  ## Boşsa buradaki robot oynar
var _open := {}                              ## Açığı süren düşman → açığın başındaki canı


func _process(_delta: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	clock += delta
	ticks += 1


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true, "forest_spirit_met": true}
	var tough := load("res://data/enemies/kormos_tough.tres") as ToughRules
	for change: String in OS.get_environment("KUT_SERT").split(",", false):
		tough.set(change.get_slice("=", 0), str_to_var(change.get_slice("=", 1)))
	game = (load(GAME) as PackedScene).instantiate() as GameWorld
	add_child(game)
	player = game.player
	style = args[1]
	if style in ["acemi", "siradan", "usta"]:
		robot = FlawedMainPlayer.new()
		robot.game = game
		robot.play_as(style)
		add_child(robot)
	player.died.connect(func() -> void: _fallen = true)
	player.health.changed.connect(func(hp: int, _max: int) -> void:
		if hp < _last_hp:
			_hurt_count += 1
			_note_hurt()
		_last_hp = hp)
	player.dash.started.connect(func() -> void: _sums["dash"] += 1)
	player.parry.clashed.connect(func(_c: Vector2, _f: float, _s: ParrySettings) -> void: _sums["parry"] += 1)
	player.combat.hit_landed.connect(func(_s: AttackStep) -> void:
		_sums["isabet"] += 1
		_sums["agir"] += int(player.combat.move == PlayerCombat.Move.HEAVY))
	if args[0] == "pencere":
		await _measure_window()
		get_tree().quit()
		return
	var index := -1
	for i in game.loader.level_count():
		if game.loader.level_id(i).begins_with(args[0]):
			index = i
	var count := int(args[2]) if args.size() > 2 else 20
	for attempt in count:
		seed(500 + attempt)
		await _attempt(index)
	var line := ""
	for key: String in _sums:
		line += "%s %.2f  " % [key, _sums[key] / float(count)]
	print("ODA %s %s (%d deneme)  %s" % [args[0], args[1], count, line])
	print("  darbeler: ", _causes)
	get_tree().quit()


func _attempt(index: int) -> void:
	_attempts += 1
	_let_go()
	_plans.clear()
	_open.clear()
	game.killed_iids.clear()
	game.load_level(index)
	player.health.fill()
	player.corruption.add(-1000)
	player.state = Player.State.MOVE
	for enemy: Enemy in _alive():            # her deneme biraz başka: yoksa hepsi aynı oyun olur
		enemy.global_position.x += randf_range(-10.0, 10.0)
	await _frames(randi_range(15, 50))
	_fallen = false
	_turned = true
	_next_hit = 0
	_next_dash = 0
	var boss := game._room_boss
	if boss:
		_push(&"move_right", 400)
		while boss.state <= ForestSpirit.State.WAKING:
			_lift()
			if get_tree().paused:
				Events.dialog_finished.emit(boss._pending_dialog)
				get_tree().paused = false
			await get_tree().physics_frame
		_let_go()
	var began := clock
	_hurt_count = 0
	if robot:
		robot.random.seed = index * 1000 + _attempts
		robot.is_playing = true
	while clock - began < LIMIT and not _fallen:
		if boss:
			if boss.state >= ForestSpirit.State.STAGGER:
				break
		elif _alive().is_empty():
			break
		if boss:
			_fight_boss(boss)
		elif robot == null:
			_fight()
		_lift()                              # karardan sonra: süren yön bırakılıp yeniden basılmasın, çift basış dash sayılır
		_watch_openings()
		await _frames(1)
	_watch_openings()
	if robot:
		robot.is_playing = false
		robot.let_go()
	_sums["darbe"] += _hurt_count
	_sums["olum"] += int(_fallen)
	_sums["bitmeyen"] += int(clock - began >= LIMIT)
	_sums["darbesiz"] += int(_hurt_count == 0)
	_sums["sure"] += clock - began
	print("  deneme: %.1f sn, darbe %d%s" % [clock - began, _hurt_count, ", OLDU" if _fallen else ""])
	if clock - began >= LIMIT:
		print("    BITMEDI: robot %s, kalan %s" % [player.global_position, _alive().map(func(e: Enemy) -> Array: return [e.name, e.global_position, e.hp])])
	_let_go()
	await _frames(40)


func _note_hurt() -> void:
	var cause := "?"
	if game._room_boss:
		cause = "boss %s, %d birim, robot %s" % [ForestSpirit.State.keys()[game._room_boss.state], int(absf(game._room_boss.global_position.x - player.global_position.x) / 20.0) * 20, Player.State.keys()[player.state]]
	else:
		var best := INF
		for enemy: Enemy in _alive():
			var gap := absf(enemy.global_position.x - player.global_position.x)
			var strikes: bool = (enemy is Kormos and enemy.state == Kormos.State.STRIKE) or (enemy is Boar and enemy.state == Boar.State.RUN)
			if gap < best or strikes:
				best = -1.0 if strikes else gap
				cause = "%s%s, robot %s" % [(enemy.get_script() as Script).get_global_name(), " (gormedi)" if _plans.get(enemy, 0.0) == INF else "", Player.State.keys()[player.state]]
	_causes[cause] = _causes.get(cause, 0) + 1


# ---------------- Tuşlar ----------------

func _push(action: StringName, frames: int) -> void:
	if action == &"move_left":
		_drop(&"move_right")
	elif action == &"move_right":
		_drop(&"move_left")
	_press(action)
	_keys[action] = ticks + frames


func _drop(action: StringName) -> void:
	_release(action)
	_keys.erase(action)


func _lift() -> void:
	for action: StringName in _keys.keys():
		if ticks >= _keys[action]:
			_drop(action)


func _let_go() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack", &"parry"]:
		_release(action)
	_keys.clear()


func _toward(x: float) -> StringName:
	return &"move_right" if x > player.global_position.x else &"move_left"


# ---------------- Odalar ----------------

func _alive() -> Array[Enemy]:
	var found: Array[Enemy] = []
	for item: Variant in game._room_enemies:
		if is_instance_valid(item) and not (item as Enemy).dead:
			found.append(item as Enemy)
	return found


## Düşmanın bu hamlesine karşılık: bir kez seçilir, zamanı insan gibi oynar. Şimdi yapılacaksa true
func _answers(enemy: Enemy) -> bool:
	var gap := enemy.global_position.x - player.global_position.x
	var facing: float = enemy.get("facing") if enemy.get("facing") != null else 0.0
	var swinging: bool = (enemy is Kormos and enemy.state in [Kormos.State.RAISE, Kormos.State.HOLD]) or (enemy is Boar and enemy.state == Boar.State.RUN)
	if not swinging:
		_plans.erase(enemy)
		return false
	if gap * facing > 0.0 or absf(gap) > (48.0 if enemy is Kormos else 150.0):
		return false
	if not _plans.has(enemy):
		var parries := style == "karsilayan"
		var at := randfn(0.5, 0.035) if parries else randf_range(0.36, 0.52)
		if enemy is Boar:
			at = randfn(62.0, 10.0) if parries else randf_range(55.0, 85.0)
		_plans[enemy] = INF if randf() < SLIP else at
	var plan: float = _plans[enemy]
	if plan == INF or plan < 0.0 or (style != "karsilayan" and ticks < _next_dash):
		return false
	if (enemy is Kormos and (enemy as Kormos)._swing_time() >= plan) or (enemy is Boar and absf(gap) <= plan):
		_plans[enemy] = -1.0
		return true
	return false


func _fight() -> void:
	var alive := _alive()
	var near := alive[0]
	var threat: Enemy = null
	for enemy: Enemy in alive:
		if absf(enemy.global_position.x - player.global_position.x) < absf(near.global_position.x - player.global_position.x):
			near = enemy
		if _answers(enemy):
			threat = enemy
	if threat:
		_drop(&"attack")
		if style == "karsilayan":
			_push(_toward(threat.global_position.x), 2)
			_push(&"parry", 3)
		else:
			_dash_to(_toward(threat.global_position.x))
		return
	if _strike_after_dash(near.global_position.x):
		return
	var gap := near.global_position.x - player.global_position.x
	if near is CorruptionShade and absf(gap) < SHADE_NEAR:
		if not player.combat.is_attacking():
			_walk(2.0 * player.global_position.x - near.global_position.x)
		return
	if absf(gap) > (36.0 if near is CorruptionShade else 30.0) and not player.combat.is_attacking():
		_walk(near.global_position.x)
	elif absf(gap) < 48.0:
		_mash(near.global_position.x, near.get("_parry") != null)


func _dash_to(direction: StringName) -> void:
	if ticks < _next_dash:
		return
	_push(direction, 10)
	_push(&"dash", 3)
	_next_dash = ticks + 28
	_turned = false


## Dash sürerken dönüp vuruşa basar: iki kuralda da aynı tuşlar
func _strike_after_dash(x: float) -> bool:
	if player.state != Player.State.DASH:
		return false
	if not _turned and player.dash._timer < 0.1:
		_turned = true
		_push(_toward(x), 8)
		_push(&"attack", 3)
	return true


## Yürür; önü kapalıysa zıplar
func _walk(x: float) -> void:
	_push(_toward(x), 2)
	if player.is_on_wall() and player.is_on_floor():
		_push(&"jump", 16)


## Vuruş tuşuna insan gibi aralıklı basar; sersem düşmanda 3. vuruşun tuşunu bırakmaz: ağır vuruşa bağlanır
func _mash(x: float, stunned: bool) -> void:
	if ticks < _next_hit or not (player.combat.in_recovery() or not player.combat.is_attacking()):
		return
	if player.facing != signf(x - player.global_position.x):
		_push(_toward(x), 3)
	var third := stunned and player.combat._index == (1 if player.combat.is_attacking() else 2)
	_push(&"attack", 72 if third else 3)
	_next_hit = ticks + (74 if third else randi_range(8, 15))


## Domuzun ve Körmös'ün açığı: soluklanırken ya da karşılanınca sersemken yediği hasar
func _watch_openings() -> void:
	for enemy: Enemy in _alive():
		if enemy is not Boar:
			continue
		var open: bool = enemy.state in [Boar.State.PANT, Boar.State.STAGGER]
		if open and not _open.has(enemy):
			_open[enemy] = enemy.hp
			_sums["acik"] += 1
		elif not open and _open.has(enemy):
			_sums["acikta hasar"] += _open[enemy] - enemy.hp
			_open.erase(enemy)
	for enemy: Variant in _open.keys():
		if not is_instance_valid(enemy) or (enemy as Enemy).dead:
			_sums["acikta hasar"] += _open[enemy]
			_open.erase(enemy)


# ---------------- Boss ----------------

func _fight_boss(boss: ForestSpirit) -> void:
	var x := boss.global_position.x
	var gap := absf(x - player.global_position.x)
	var open := boss.is_open()
	for node: Node in game._level_root.get_children():      # dalga: üstünden atlanır; üstüne koşuyorsa daha erken
		var wave := node as ShockWave
		if wave == null or (player.global_position.x - wave.global_position.x) * wave.direction <= 0.0:
			continue
		var early := 34.0 + maxf(-player.velocity.x * wave.direction, 0.0) * 0.16
		if absf(player.global_position.x - wave.global_position.x) < early and player.is_on_floor() and _sees("dalga"):
			_drop(&"attack")
			_push(&"jump", 12)
	if _strike_after_dash(x):
		return
	if open:
		_plans.clear()
	# Kök ve çarpış: ikisi de alçak, zamanında zıplayan üstünde kalır
	var due := (boss.state == ForestSpirit.State.SWEEP_TELEGRAPH and boss._timer < (0.06 if gap > 70.0 else 0.15)) or (boss.state == ForestSpirit.State.SLAM_TELEGRAPH and boss._timer < 0.14 and gap < 70.0)
	if due and player.is_on_floor():
		if _sees("hamle"):
			_drop(&"attack")
			_push(&"jump", 16)
		return
	if open and (boss._timer > LEAVE or style == "israrci" or (style == "sokulan" and boss._timer > 0.3)):
		if gap > BOSS_HALF + 20.0 and not player.combat.is_attacking():
			if gap > 100.0:
				_dash_to(_toward(x))
			else:
				_walk(x)
		elif style == "sokulan" and player.combat._index == 2 and player.combat.is_attacking() and boss._timer > LEAVE:
			if player.combat.in_recovery() and player.dash._cooldown_timer <= 0.0:
				_dash_to(_toward(x))             # 3. vuruşun toparlanmasını dash keser, dönüp vurur
		elif gap < BOSS_HALF + 30.0:
			_mash(x, false)
		return
	match style:
		"israrci":                               # hiç çekilmez, kapalıyken de vurur
			if gap > BOSS_HALF + 20.0:
				_walk(x)
			elif gap < BOSS_HALF + 9.0:
				_walk(2.0 * player.global_position.x - x)
			else:
				_mash(x, false)
		"sokulan":                               # dibinde bekler, değmez, yalnız açıkta vurur
			if gap > BOSS_HALF + 20.0:
				_walk(x)
			elif gap < BOSS_HALF + 11.0:
				if open and gap < BOSS_HALF + 4.0 and player.dash._cooldown_timer <= 0.0:
					_turned = true               # açık bitiyor, gövdesinin içinde: dash'le çıkar
					_push(_toward(2.0 * player.global_position.x - x), 10)
					_push(&"dash", 3)
				else:
					_walk(2.0 * player.global_position.x - x)
		_:
			if player.global_position.x > x:     # sağı duvar: içinden dash atıp sola döner
				if player.dash._cooldown_timer <= 0.0:
					_turned = true
					_push(&"move_left", 10)
					_push(&"dash", 3)
			elif gap < 60.0 and player.dash._cooldown_timer <= 0.0:
				_turned = true
				_push(&"move_left", 10)
				_push(&"dash", 3)
			elif gap < 92.0:
				_walk(2.0 * player.global_position.x - x)
			elif gap > 110.0:
				_walk(x)


## Boss'un bu hamlesini görür mü: bir kez karar verilir, arada kaçırır
func _sees(what: String) -> bool:
	if not _plans.has(what):
		_plans[what] = randf() >= SLIP
	return _plans[what]


## Boss'un açık penceresine sığan en çok hasar: yanında durup durmadan vuran, dash'le toparlanmayı kesen, ağır vuruşa basan
func _measure_window() -> void:
	for how: String in ["kombo", "kombo ve dash", "basili"]:
		var text := ""
		for start: float in [34.0, 90.0]:                # yanında, uzakta
			_let_go()
			await _frames(60)
			game.load_level(game.main_order[4])
			await _frames(20)
			var boss := game._room_boss
			boss.set_physics_process(false)
			player.place_at(Vector2(boss.global_position.x - start, boss.global_position.y - 2.0))
			player.facing = 1.0
			await _frames(60)
			boss.state = ForestSpirit.State.SLAM_WINDOW
			boss.layer = 9999
			var began := clock
			var at := {}
			while clock - began < 6.0:
				var x := boss.global_position.x
				var gap := absf(x - player.global_position.x)
				for limit: float in [1.3, 1.5, 6.0]:
					if clock - began <= limit - 0.017:
						at[limit] = 9999 - boss.layer
				if not _strike_after_dash(x):
					if gap > BOSS_HALF + 20.0 and not player.combat.is_attacking():
						if gap > 80.0:
							_dash_to(_toward(x))
						_push(_toward(x), 2)
					elif how == "kombo ve dash" and player.combat.is_attacking() and player.combat._index == 2 and player.combat.in_recovery():
						_dash_to(_toward(x))
					elif how == "basili":
						if not Input.is_action_pressed("attack"):
							_push(&"attack", 600)
						elif player.combat.move == PlayerCombat.Move.HEAVY and player.combat.in_recovery():
							_drop(&"attack")
					elif player.combat.in_recovery() or not player.combat.is_attacking():
						_mash_fast(x)
				_lift()
				await _frames(1)
			text += "  %s: 1,3 sn'de %d, 1,5 sn'de %d, 6 sn'de %d" % ["yaninda" if start < 50.0 else "uzaktan", at[1.3], at[1.5], at[6.0]]
		print("PENCERE %s %s" % [how, text])


## Hatasız vuruş: toparlanırken hep basılmış olur
func _mash_fast(x: float) -> void:
	if player.facing != signf(x - player.global_position.x):
		_push(_toward(x), 2)
	if not _keys.has(&"attack"):
		_push(&"attack", 2)
