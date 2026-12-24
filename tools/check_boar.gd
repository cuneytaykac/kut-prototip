extends "res://tools/check_kormos.gd"
## Kül Domuzu denetimi ve robot ölçümü (pencere açmaz). Çalıştırma koşulu check_kormos.gd ile aynı.
## godot --headless --fixed-fps 60 --path . res://tools/check_boar.tscn [-- robot | dovus | hiz] [pant_time=1.1 ...]   (yalnız ölçüm; sayı verilirse boar.tres yerine o denenir)

const BOAR_X := 1000.0               ## Üstü açık düzlüğün sağı (784–1108)
const GAP := 130.0
const RUNS := 30

var boar: Boar
var data: BoarStats
var parry: PlayerParry
var _sheet: Image                    ## Paketlenmiş sayfa
var times: Dictionary[Boar.State, float] = {}
var _keep_iron: bool = false         ## _ready_up demir yüzü onarmasın
var _touch: Dictionary[float, int] = {}   ## Aralık → donmanın başından hasarın işlendiği kareye


func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > 1500 * FPS:
		print("TAKILDI: süre doldu")
		get_tree().quit(1)


func _play() -> void:
	room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if node is Enemy or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	parry = player.parry
	add_child(room)
	parry = player.parry
	boar = _add("res://scenes/boar.tscn", BOAR_X) as Boar
	data = boar.stats as BoarStats
	boar.state_changed.connect(func(s: Boar.State) -> void: times[s] = clock)
	_sheet = boar.visual.body.texture.get_image()
	await _frames(5)
	for argument: String in OS.get_cmdline_user_args():
		if argument.contains("="):
			data.set(argument.get_slice("=", 0), argument.get_slice("=", 1).to_float())
	if "robot" in OS.get_cmdline_user_args():
		await _measure()
	elif "dovus" in OS.get_cmdline_user_args():
		await _measure_fights()
	elif "hiz" in OS.get_cmdline_user_args():
		await _measure_speed()
	else:
		await _check_look()
		await _check_charge()
		await _check_jump()
		await _check_dash()
		await _check_escape()
		await _check_crowd()
		await _check_hits()
		await _check_clash()
		await _check_break()
		await _check_wall_and_edge()
		await _check_kormos_pair()
		await _check_death()
		await _check_switch()
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _add(path: String, x: float, y: float = FLOOR_Y) -> Enemy:
	var enemy := (load(path) as PackedScene).instantiate() as Enemy
	enemy.position = Vector2(x, y)
	room.add_child(enemy)
	return enemy


## Domuz BOAR_X'te, oyuncu gap kadar solunda; ikisi de dinlenmiş. Domuz hemen eşelemeye başlar
func _ready_up(gap: float = GAP, boar_x: float = BOAR_X, y: float = FLOOR_Y) -> void:
	_release_all()
	_release(&"parry")
	Engine.time_scale = 1.0
	await _until(func() -> bool: return player.state != Player.State.DEAD and not parry.frozen)
	player.on_room_entered()
	player.combat.end(false)
	player.combat.drop_buffer()
	player.state = Player.State.MOVE
	player.place_at(Vector2(boar_x - gap, y))
	player.health.fill()
	player._iframe_timer = 0.0
	player.dash._cooldown_timer = 0.0
	player.facing = signf(gap)
	boar.global_position = Vector2(boar_x, y)
	boar.velocity = Vector2.ZERO
	boar.hp = boar.stats.max_hp
	boar._enter(Boar.State.IDLE)
	boar._cooldown = 0.2
	boar._crowded = 0.0
	boar.visual.restore()
	if not _keep_iron:
		boar._breaking = false
		boar._iron_broken = false
		boar.visual.mend_iron()
	times.clear()
	await _frames(3)


func _reach(wanted: Boar.State, limit: float = 6.0) -> bool:
	var end := clock + limit
	while boar.state != wanted and clock < end:
		await _frames(1)
	return boar.state == wanted


## Burnun oyuncuya değmesine kalan süre (koşmuyorsa INF)
func _contact_in() -> float:
	if boar.state != Boar.State.RUN:
		return INF
	return ((player.global_position.x - boar.global_position.x) * boar.facing - data.hit_front - 6.0) / data.run_speed


func _between(from: Boar.State, to: Boar.State) -> float:
	return times.get(to, INF) - times.get(from, 0.0)


func _near(value: float, wanted: float, slack: float = 0.018) -> bool:
	return absf(value - wanted) <= slack


# ---------------- Denetim ----------------

## Ekrandaki karenin hangi hareketten olduğu
func _clip() -> StringName:
	var clips := boar.visual.clips
	var found: StringName
	for clip: StringName in clips.first:
		if clips.first[clip] <= boar.visual.body.frame and (found.is_empty() or clips.first[clip] > clips.first[found]):
			found = clip
	return found


## Sayfadaki karenin dolu alanı, köke göre ve birimle (sola bakar)
func _frame_box(frame: int) -> Rect2:
	var body := boar.visual.body
	var size := Vector2i(_sheet.get_size()) / Vector2i(body.hframes, body.vframes)
	var used := _sheet.get_region(Rect2i(Vector2i(frame % body.hframes, frame / body.hframes) * size, size)).get_used_rect()
	return Rect2((Vector2(used.position) + body.offset) * body.scale, Vector2(used.size) * body.scale)


func _check_look() -> void:
	var visual := boar.visual
	var clips := visual.clips
	var idle := _frame_box(clips.first[&"idle"])
	_check("boy 48, yukseklik 34, ayak yerde", absf(idle.size.x - 48.0) <= 0.5 and absf(idle.size.y - 34.0) <= 0.5 and absf(idle.end.y) < 0.2, idle)
	var feet: Array[float] = []
	for frame in clips.first[&"stun"] + 8:
		if not clips.eyes.has(frame) or frame <= clips.first[&"hold"]:    # atılış ve koşuda havada kalabilir
			feet.append(_frame_box(frame).end.y)
	_check("ayak tabani: yerdeki her karede 1 birim icinde", feet.max() < 1.0 and feet.min() > -0.2, [feet.min(), feet.max()])
	await _ready_up()
	_check("sola bakar: resim aynasiz", visual.scale.x == 1.0 and boar.facing == -1.0)
	await _ready_up(-GAP, 950.0)
	_check("saga doner: ayna, gozu de", visual.scale.x == -1.0 and boar.facing == 1.0 and visual.eye_glow.get_parent() == visual.body)
	# Bir tur: her hâlde hangi hareketler görünüyor, göz hangisinde yanıyor
	await _ready_up()
	boar._cooldown = 1.0
	player._iframe_timer = 9.0
	var seen: Dictionary[Boar.State, Array] = {}
	var lit: Array[StringName] = []
	var steps: Array[int] = []
	var wrong_eye := 0
	var end := clock + 8.0
	while clock < end and not (seen.has(Boar.State.BACK) and seen.has(Boar.State.PANT) and steps.size() >= 6):
		if steps.is_empty() and boar._cooldown < 0.7:
			player.global_position.x = BOAR_X - 90.0      # yaklaşınca geri yürür
		var clip := _clip()
		var list: Array = seen.get_or_add(boar.state, [])
		if clip not in list:
			list.append(clip)
		if visual.eye_lit() and clip not in lit:
			lit.append(clip)
		wrong_eye += int(visual.eye_lit() != clips.eyes.has(visual.body.frame))
		if boar.state == Boar.State.BACK and (steps.is_empty() or steps.back() != visual.body.frame):
			steps.append(visual.body.frame)
		await _frames(1)
	var wanted: Dictionary = {Boar.State.IDLE: [&"idle"], Boar.State.BACK: [&"walk"], Boar.State.PAW: [&"windup"], Boar.State.HOLD: [&"hold"],
		Boar.State.RUN: [&"launch", &"run"], Boar.State.SKID: [&"skid"], Boar.State.PANT: [&"pant"]}
	for state: Boar.State in wanted:
		_check("klip: %s" % Boar.State.keys()[state], seen.get(state, []) == wanted[state], seen.get(state, []))
	_check("goz yalniz donarken, atilirken, kosarken yanar", lit == ([&"hold", &"launch", &"run"] as Array[StringName]) and wrong_eye == 0, lit)
	var back := steps.size() >= 6
	for i in range(1, steps.size()):
		back = back and (steps[i] == steps[i - 1] - 1 or steps[i] == steps[i - 1] + 15)
	_check("geri yururken kareler tersten, durusa en yakindan", back and steps[0] - clips.first[&"walk"] == 15, steps)
	await _check_windup()


## Hazırlık klibi eşeleme süresine yayılır; çökerken bir kez toz
func _check_windup() -> void:
	var visual := boar.visual
	await _ready_up()
	visual.ash.clear()
	await _reach(Boar.State.PAW)
	var bursts := 0
	var before := visual.ash._grains.size()
	var frames: Array[int] = []
	while boar.state == Boar.State.PAW:
		var now := visual.ash._grains.size()
		bursts += int(now > before)
		before = now
		var frame := visual.body.frame - visual.clips.first[&"windup"]
		if frames.is_empty() or frames.back() != frame:
			frames.append(frame)
		await _frames(1)
	_check("hazirlik: 8 kare sirayla, tek toz", frames == ([0, 1, 2, 3, 4, 5, 6, 7] as Array[int]) and bursts == 1, [frames, bursts])


func _check_charge() -> void:
	await _ready_up()
	await _reach(Boar.State.PAW)
	_check("hazirlikta goz sonuk", not boar.visual.eye_lit())
	await _reach(Boar.State.HOLD)
	_check("donarken goz yanar", boar.visual.eye_lit())
	await _reach(Boar.State.RUN)
	var start := boar.global_position.x
	await _frames(6)
	_check("kosu hizi", _near((start - boar.global_position.x) / 0.1, data.run_speed, 8.0), (start - boar.global_position.x) / 0.1)
	await _until(func() -> bool: return player.health.hp < 5 or boar.state != Boar.State.RUN)
	_check("duran oyuncuya carpar, can 1 gider", player.health.hp == 4 and boar.state == Boar.State.RUN)
	var seen := absf(boar.global_position.x - player.global_position.x)
	_check("  carptigi anda burnu gercekten degiyor", seen <= data.hit_front + 6.0 and seen > 12.0, seen)
	await _reach(Boar.State.PANT)
	_check("  soluklanirken goz sonuk", not boar.visual.eye_lit())
	var away := 0.0
	await _reach(Boar.State.IDLE)
	_check("sure: eseler, donar", _near(_between(Boar.State.PAW, Boar.State.HOLD), data.paw_time) and _near(_between(Boar.State.HOLD, Boar.State.RUN), data.hold_time))
	_check("sure: kayar, soluklanir", _near(_between(Boar.State.SKID, Boar.State.PANT), data.skid_time) and _near(_between(Boar.State.PANT, Boar.State.IDLE), data.pant_time))
	_check("  tek kosuda tek darbe", player.health.hp == 4)
	var from := boar.global_position.x
	await _reach(Boar.State.PAW)
	away = absf(boar.global_position.x - from)
	_check("kosular arasi bekler", _near(_between(Boar.State.IDLE, Boar.State.PAW), data.attack_cooldown, 0.2) or times.has(Boar.State.BACK), [times, away])


## Temasa `early` kala zıplar. (darbe yedi mi, indiğinde aradaki açıklık)
func _leap_over(early: float) -> Vector2:
	await _ready_up()
	await _reach(Boar.State.RUN)
	await _until(func() -> bool: return _contact_in() <= early or boar.state != Boar.State.RUN)
	_press(&"jump")
	await _wait(0.1)
	await _until(player.is_on_floor)
	_release(&"jump")
	return Vector2(5 - player.health.hp, absf(boar.global_position.x - player.global_position.x))


func _check_jump() -> void:
	var good := 0
	var worst := 0.0
	for i in 18:
		var result := await _leap_over(0.02 + i * 0.025)
		if result.x == 0.0:
			good += 1
			worst = maxf(worst, result.y)
	_check("ustunden ziplanir: basis payi", good >= 6, "%d ms" % (good * 25))
	_check("  yanina inilir", worst < 100.0, worst)
	await _leap_over(0.12)
	var landed := clock
	while boar.hp == boar.stats.max_hp and boar.state >= Boar.State.SKID:
		await _close_on()
	_check("  soluklanirken yetisilir", boar.hp < boar.stats.max_hp and boar.state == Boar.State.PANT, clock - landed)


## Yanına koşup vurur; bir adım
func _close_on() -> void:
	var gap := boar.global_position.x - player.global_position.x
	var toward := &"move_right" if gap > 0.0 else &"move_left"
	if absf(gap) > 44.0:
		_press(toward)
		await _frames(1)
	else:
		if signf(gap) != player.facing:
			await _hold(toward, 0.03)
		_release_all()
		await _strike()


## Temasa `early` kala üstüne dash. Sonra yetişip vurur; toparlanma bitene kadar giden can (darbe yediyse -1)
func _dash_through(early: float) -> int:
	await _ready_up()
	await _reach(Boar.State.RUN)
	await _until(func() -> bool: return _contact_in() <= early or boar.state != Boar.State.RUN)
	_press(&"move_right")
	await _tap(&"dash")
	await _until(func() -> bool: return player.state != Player.State.DASH)
	_release(&"move_right")
	if player.health.hp < 5:
		return -1
	while boar.state == Boar.State.RUN or boar.state == Boar.State.SKID or boar.state == Boar.State.PANT:
		await _close_on()
	_release_all()
	return boar.stats.max_hp - boar.hp


func _check_dash() -> void:
	var good := 0
	var full := 0
	for i in 10:
		var taken := await _dash_through(0.01 + i * 0.0167)
		if taken >= 0:
			good += 1
			full += int(taken >= 4)
	_check("icinden dash atilir: basis payi", good >= 5, "%d ms" % int(good * 16.7))
	_check("  yetisilir, tam kombo sigar (son anda atilan haric)", full >= good - 1, [full, good])


func _check_escape() -> void:
	for dash: bool in [false, true]:
		await _ready_up()
		await _reach(Boar.State.RUN)
		_press(&"move_left")
		if dash:
			await _tap(&"dash")
		await _until(func() -> bool: return player.health.hp < 5 or boar.state != Boar.State.RUN)
		_check("kosu basladiktan sonra geriye %s kurtarmaz" % ("dash" if dash else "yurumek"), player.health.hp == 4, absf(boar.global_position.x - player.global_position.x))


## Dibine giren oyuncu: domuz mesafe açar, açamazsa yine de koşar
func _check_crowd() -> void:
	await _ready_up(30.0)
	var began := clock
	while clock - began < 6.0 and boar.state != Boar.State.PAW:
		var gap := boar.global_position.x - player.global_position.x
		if absf(gap) > 28.0:
			_press(&"move_right")
		else:
			_release(&"move_right")
		await _frames(1)
	_release_all()
	_check("dibindeki oyuncuya da kosar, en cok 1 sn'de eseler", boar.state == Boar.State.PAW and clock - began < 1.0, clock - began)
	await _until(func() -> bool: return player.health.hp < 5 or boar.state == Boar.State.PANT)
	_check("  ve carpar", player.health.hp == 4)


func _blow(damage: int, crushing: bool, knockback: float = 80.0) -> void:
	var hit := HitData.create(damage, 1.0, knockback, boar.global_position.x - 20.0)
	hit.crushing = crushing
	boar.take_hit(hit)


func _check_hits() -> void:
	await _ready_up()
	await _reach(Boar.State.PAW)
	var x := boar.global_position.x
	_blow(2, false, 220.0)
	await _frames(1)
	_check("kombo hazirligi kesmez", boar.state == Boar.State.PAW and _clip() == &"windup", _clip())
	await _wait(0.2)
	_check("  3 birim itilir", _near(boar.global_position.x - x, 3.0, 0.5), boar.global_position.x - x)
	_blow(3, true)
	_check("agir vurus hazirligi keser", boar.state == Boar.State.STAGGER and boar.hp == 3 and _clip() == &"stun", [boar.hp, _clip()])
	await _reach(Boar.State.IDLE)
	_check("  400 ms sersemler", _near(_between(Boar.State.STAGGER, Boar.State.IDLE), data.stagger_time))
	await _ready_up()
	await _reach(Boar.State.RUN)
	_blow(3, true)
	await _frames(2)
	_check("  darbe klibi oynamaz", _clip() == &"launch" or _clip() == &"run", _clip())
	_check("kosarken agir vurus durdurmaz", boar.state == Boar.State.RUN and boar.hp == 5 and absf(boar.velocity.x) == data.run_speed)
	await _reach(Boar.State.PANT)
	_blow(1, false)
	_check("soluklanirken vurus: darbe klibi", _clip() == &"hurt", _clip())
	await _wait(0.34)
	_check("  sonra yine soluk", _clip() == &"pant" and boar.state == Boar.State.PANT, _clip())
	var kinds: Array = []
	for step: AttackStep in player.combat.combo.steps + ([player.combat.air_step, player.combat.heavy_step, player.combat.slam_step] as Array[AttackStep]):
		kinds.append(step.crushing)
	_check("yalniz agir vurus ve cakis sersemletir", kinds == [false, false, false, false, true, true], kinds)


## Koşusu karşılandı mı
func _met() -> bool:
	return boar.state == Boar.State.STAGGER


## Temasa göre `at` sn'de (eksi: erken) parry; karşılandı mı
func _parry_run(at: float, gap: float = GAP) -> bool:
	if not _touch.has(gap):                  # önce basmadan: hasar hangi karede işleniyor
		await _ready_up(gap)
		await _reach(Boar.State.HOLD)
		var count := 0
		while player.health.hp == 5 and boar.state != Boar.State.PANT:
			count += 1
			await _frames(1)
		_touch[gap] = count - 1
	await _ready_up(gap)
	await _reach(Boar.State.HOLD)
	await _frames(_touch[gap] - 1 + roundi(at * FPS))   # betikten verilen tuş bir sonraki karede işlenir; 0: pencere hasarın karesinde açılır
	_press(&"parry")
	await _until(func() -> bool: return _met() or boar.state == Boar.State.PANT)
	_release(&"parry")
	return _met() and player.health.hp == 5


## Tek basış: domuz olduğu yerde sersemler
func _check_clash() -> void:
	var sparks := parry.get_node("Sparks") as ParrySparks
	_check("parry: kosu karsilanir", await _parry_run(-0.05))
	_check("  onunde durur", _near(boar.global_position.x - player.global_position.x, data.clash_gap, 3.0), boar.global_position.x - player.global_position.x)
	var at := (sparks._clashes[0] as ParrySparks.Clash).at - player.global_position
	_check("  carpma kilicla burnun arasinda", at == data.parry_contact, at)
	var rear := boar.visual.clips.first[&"rear"]
	var held: Array[int] = []
	var lit := false
	while parry.frozen:
		if boar.visual.body.frame - rear not in held:
			held.append(boar.visual.body.frame - rear)
		lit = lit or boar.visual.eye_lit()
		await _frames(1)
	_check("  donma boyunca sahlanmis", held == ([0] as Array[int]), held)
	var left := boar.global_position.x
	var start := clock
	var order: Array[String] = []
	while clock - start < 0.4:
		var now := "%s %d" % [_clip(), boar.visual.body.frame - boar.visual.clips.first[_clip()]]
		if order.is_empty() or order.back() != now:
			order.append(now)
		lit = lit or boar.visual.eye_lit()
		await _frames(1)
	_check("  donma bitince iner, sonra sersemler", order.slice(int(order[0] == "rear 0")).slice(0, 3) == ["rear 1", "rear 2", "stun 0"], order)
	_check("  goz sonuk", not lit)
	_check("  icinden gecmez, geri teper", boar.global_position.x - left >= 10.0 and boar.global_position.x > player.global_position.x, boar.global_position.x - left)
	_check("  sonra sersem", _clip() == &"stun", _clip())
	await _reach(Boar.State.IDLE)
	_check("  1,9 sn sersem", _near(clock - start, parry.settings.stagger_time, 0.04), clock - start)
	await _parry_run(-0.05)
	boar.hp = 20
	for i in 3:
		await _strike()
	_press(&"attack")
	await _until(func() -> bool: return boar.hp <= 9 or boar.state == Boar.State.IDLE)
	_release(&"attack")
	_check("  kombo ve agir vurus sigar (her biri +1)", boar.hp <= 9 and boar.state != Boar.State.IDLE, 20 - boar.hp)
	await _wait(0.3)


## Donmada da yürüyen süre (clock durur)
func _real() -> float:
	return float(_elapsed) / FPS


## Donma bitene dek bekler
func _thaw() -> void:
	await _until(func() -> bool: return not parry.frozen)


## Donmanın gerçek süresi; çarpmadan hemen sonra çağrılır
func _freeze_time() -> float:
	var began := _real()
	await _until(func() -> bool: return not parry.frozen)
	return _real() - began


func _kormos_at(x: float) -> Kormos:
	var other := _add("res://scenes/kormos.tscn", x) as Kormos
	other.process_mode = Node.PROCESS_MODE_DISABLED
	return other


## Demir yüzün bu karede ne hâlde çizildiği
func _heat() -> float:
	return boar.visual._material.get_shader_parameter(&"heat")


func _is_bare() -> bool:
	return boar.visual._material.get_shader_parameter(&"broken")


func _check_break() -> void:
	var shards := boar.visual.shards
	await _parry_run(-0.05)
	_check("ilk Q: carpma aninda akkor, demir yerinde", _heat() == 1.0 and not _is_bare() and shards.shown() == 0, _heat())
	var from := boar.global_position.x
	var held := await _freeze_time()
	_check("  donma bugunku kadar", _near(held, parry.settings.hitstop, 0.034), held)
	await _frames(2)
	_check("  donma biter bitmez kirilir, sahlanmis", _is_bare() and _heat() == 0.0 and _clip() == &"rear" and Engine.time_scale == 1.0, [_is_bare(), _clip()])
	_check("  12-16 parca, hasar yok", shards.shown() >= 12 and shards.shown() <= 16 and boar.hp == 8, [shards.shown(), boar.hp])
	await _wait(0.4)
	_check("  geriye 10-15 birim", boar.global_position.x - from >= 10.0 and boar.global_position.x - from <= 15.0, boar.global_position.x - from)
	_check("  sersem", _clip() == &"stun" and boar.state == Boar.State.STAGGER, _clip())
	await _reach(Boar.State.IDLE)
	_check("  toplam 1,9 sn", _near(_between(Boar.State.STAGGER, Boar.State.IDLE), parry.settings.stagger_time, 0.034), _between(Boar.State.STAGGER, Boar.State.IDLE))
	_check("  parcalar yere duser, sonunda kaybolur", shards._shards.all(func(s: IronShards.Shard) -> bool: return s.position.y <= FLOOR_Y) and shards.time_left() < 0.1, shards.time_left())
	# Vuruşlar +1
	await _parry_run(-0.05)
	boar.hp = 20
	await _tap(&"attack")
	await _until(func() -> bool: return boar.hp < 20 or boar.state == Boar.State.IDLE)
	_check("donmada basilan vurus deger: 1+1", boar.hp == 18, 20 - boar.hp)
	for i in 3:
		await _strike()
	_check("  kombonun uc vurusu da yetisir: 2+2+3", boar.hp <= 13, 20 - boar.hp)
	await _parry_run(-0.05)
	await _thaw()
	await _frames(2)
	boar.hp = 20
	_blow(3, true)
	_check("  agir vurus: 3+1", boar.hp == 16, 20 - boar.hp)
	# Yalnız Q kırar
	await _ready_up()
	boar.hp = 20
	for crushing: bool in [false, true]:
		_blow(2, crushing)
	await _frames(2)
	_check("vurus ve agir vurus kirmaz, +1 almaz", not _is_bare() and boar.hp == 16 and shards.shown() == 0, 20 - boar.hp)
	await _ready_up()
	await _reach(Boar.State.PANT, 8.0)
	boar.hp = 20
	player._iframe_timer = 9.0
	_press(&"jump")
	_press(_toward_boar())
	await _until(func() -> bool: return not player.is_on_floor() and absf(boar.global_position.x - player.global_position.x) < 60.0)
	_release(&"jump")
	await _until(func() -> bool: return absf(boar.global_position.x - player.global_position.x) < 44.0)
	await _tap(&"attack")
	await _until(func() -> bool: return boar.hp < 20 or boar.state != Boar.State.PANT)
	_release_all()
	_check("  havadan da kirmaz", not _is_bare() and boar.hp == 19, 20 - boar.hp)
	await _until(player.is_on_floor)
	# Aynı domuzda ikinci Q
	_keep_iron = true
	await _ready_up()
	boar._iron_broken = true
	boar.visual._material.set_shader_parameter(&"broken", true)
	boar.visual.shards.clear()
	await _parry_run(-0.05)
	_check("ikinci Q: akkor olmaz, sahlanir", _heat() == 0.0 and _is_bare() and _clip() == &"rear" and boar.state == Boar.State.STAGGER, [_heat(), _clip()])
	await _thaw()
	await _wait(0.4)
	_check("  kirilma ve parca yok, bugunku itilme", shards.shown() == 0 and boar.global_position.x - player.global_position.x - data.clash_gap > 15.0, boar.global_position.x - player.global_position.x)
	boar.hp = 20
	_blow(1, false)
	_check("  +1 surer", boar.hp == 18, 20 - boar.hp)
	await _reach(Boar.State.IDLE)
	_check("  1,9 sn", _near(_between(Boar.State.STAGGER, Boar.State.IDLE), parry.settings.stagger_time, 0.034))
	_keep_iron = false
	# Parçalar
	var near := _kormos_at(BOAR_X - 60.0)
	var far := _kormos_at(BOAR_X - 60.0)
	await _parry_run(-0.05)
	near.global_position = Vector2(boar.global_position.x + 55.0, FLOOR_Y)
	far.global_position = Vector2(boar.global_position.x + 130.0, FLOOR_Y)
	for other: Kormos in [near, far]:
		other.process_mode = Node.PROCESS_MODE_INHERIT
	await _thaw()
	await _frames(2)
	_check("parcalar: yakindaki Kormos 1 yer, sersemler", near.hp == 5 and near.state == Kormos.State.STAGGER, [near.hp, near.state])
	_check("  uzaktaki etkilenmez, oyuncu da", far.hp == 6 and far.state != Kormos.State.STAGGER and player.health.hp == 5, far.hp)
	near.free()
	far.free()
	await _check_break_death()


func _check_break_death() -> void:
	var visual := boar.visual
	for frozen: bool in [true, false]:
		await _parry_run(-0.05)
		if not frozen:
			await _thaw()
			await _frames(2)
		boar.respawns = true
		boar.respawn_time = 3.0
		boar.hp = 1
		_blow(1, false)
		await _frames(1)
		_check("%s olur: dagilir" % ("donmada" if frozen else "kirilirken"), boar.dead and visual.ash_dissolve.is_playing() and (visual.body.texture == visual.bare_death) == not frozen, visual.shards.shown())
		await _wait(0.3)
		_check("  oluyken kirilmaz", (visual.shards.shown() > 0) == not frozen and Engine.time_scale == 1.0)
		await _until(func() -> bool: return not boar.dead)
		_check("  yeniden dogunca demiri saglam", not _is_bare() and _heat() == 0.0 and not boar._iron_broken and not boar._breaking and visual.body.texture != visual.bare_death and visual.body.hframes == 8 and visual.shards.shown() == 0)
		boar.respawns = false
	await _parry_run(-0.05)
	_check("  ve ilk Q yine kirar", _heat() == 1.0)
	player.on_room_entered()                     # çarpma sürerken oda değişti
	await _wait(0.3)
	_check("oda degisince hata yok, domuz sersem", boar.state == Boar.State.STAGGER and Engine.time_scale == 1.0)
	# Çıplak yüz karelerinin hepsi hücresinin içinde, sayfanın kendi yüzünün üstünde
	var clips := visual.clips
	var cell := Vector2(_sheet.get_size()) / Vector2(visual._layout)
	var out: Array[int] = []
	for frame in clips.faces.size():
		if not Rect2(Vector2.ZERO, cell).encloses(Rect2(clips.faces[frame], Vector2.ONE * BoarVisual.FACE_SIZE)):
			out.append(frame)
	var last: int = 0
	for clip: StringName in clips.first:
		last = maxi(last, clips.first[clip])
	_check("ciplak yuz: 67 karenin hepsi sinirin icinde", clips.faces.size() == 67 and last < 67 and out.is_empty(), [clips.faces.size(), out])


## Q'dan (ya da koşunun başından) ölüme süre ve vuruş sayısı
func _measure_speed() -> void:
	await _parry_run(-0.05)
	var met := _real()
	await _tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH or _real() - met > 1.0)
	print("carpmadan sonra oyuncunun beklemesi %.3f sn (kare payi dahil), donma %.2f" % [_real() - met, parry.settings.hitstop])
	for way: String in ["kombo", "agir", "dash"]:
		await _parry_run(-0.05)
		var pressed := _real() - 0.05
		boar.respawns = true
		var strikes := [0]
		var count := func(_step: AttackStep) -> void: strikes[0] += 1
		player.combat.hit_landed.connect(count)
		await _kill(way)
		player.combat.hit_landed.disconnect(count)
		print("ilk Q, %s: Q'dan olume %.2f sn, %d vurus, can %d" % [way, _real() - pressed, strikes[0], player.health.hp])
		_release_all()
		await _until(func() -> bool: return not boar.dead)
		boar.respawns = false


## Domuz ölene dek en sık vuruş; ilk hamle `way`
func _kill(way: String) -> void:
	var limit := _real() + 8.0
	if way == "dash":
		await _thaw()
		_press(&"move_right")
		await _tap(&"dash")
		await _until(func() -> bool: return player.state != Player.State.DASH)
		_release(&"move_right")
	elif way == "agir":
		_press(&"attack")
		await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.HEAVY and player.combat.in_recovery() or _real() > limit)
		_release(&"attack")
	var frame := 0
	while not boar.dead and _real() < limit:
		var gap := boar.global_position.x - player.global_position.x
		if player.state == Player.State.MOVE and (absf(gap) > 50.0 or signf(gap) != player.facing and absf(gap) > 10.0):
			_press(_toward_boar())
		else:
			_release(&"move_left")
			_release(&"move_right")
		if frame % 4 == 0:
			_press(&"attack")
		elif frame % 4 == 2:
			_release(&"attack")
		frame += 1
		await _frames(1)


func _toward_boar() -> StringName:
	return &"move_right" if boar.global_position.x > player.global_position.x else &"move_left"


func _check_wall_and_edge() -> void:
	await _ready_up(-100.0, 985.0)                # oyuncu sağda, bloğun (1108) önünde
	player._iframe_timer = 9.0
	await _reach(Boar.State.PANT)
	_check("duvara carpar, geri seker", boar.global_position.x > 1070.0 and boar.global_position.x < 1089.0 and not times.has(Boar.State.SKID), boar.global_position.x)
	await _reach(Boar.State.IDLE)
	_check("  1,6 sn acik", _near(_between(Boar.State.PANT, Boar.State.IDLE), data.crash_time))
	await _ready_up(80.0, 1000.0, 136.0)          # köprünün üstü; soldaki basamakla arası 32, bedeninden (40) dar: oraya geçebilir
	player._iframe_timer = 9.0
	await _reach(Boar.State.PANT)
	_check("kenardan dusmez", boar.is_on_floor() and boar.global_position.y < 137.0, boar.global_position)
	await _wait(3.0)
	_check("  sonra da dusmez", boar.global_position.y < 137.0, boar.global_position)


func _check_kormos_pair() -> void:
	var other := _add("res://scenes/kormos.tscn", BOAR_X - 60.0) as Kormos
	await _ready_up()
	player._iframe_timer = 9.0
	await _reach(Boar.State.PANT)
	_check("Kormos'un icinden gecer, ikisi birbirine vurmaz", boar.global_position.x < player.global_position.x and other.hp == 6 and boar.hp == 8, boar.global_position.x)
	other.free()


func _check_death() -> void:
	await _ready_up()
	var killed: Array[String] = []
	Events.enemy_killed.connect(func(iid: String) -> void: killed.append(iid))
	boar.respawns = true
	boar.respawn_time = 3.0
	await _reach(Boar.State.RUN)
	var x := boar.global_position.x
	for node: Node in room.get_children():
		if node is KutSpark:
			node.free()
	_blow(99, false)
	await _frames(2)
	_check("kosarken olen kayar ve dagilir", boar.dead and boar.visual.ash_dissolve.is_playing() and _clip() == &"hurt" and not boar.visual.eye_lit(), _clip())
	_check("  5 kivilcim", room.get_children().filter(func(n: Node) -> bool: return n is KutSpark).size() == 5 and killed.size() == 1)
	await _wait(0.5)
	_check("  kaydi", x - boar.global_position.x > 30.0 and boar.velocity.x == 0.0, x - boar.global_position.x)
	_check("  oluyken carpmaz", player.health.hp == 5)
	await _wait(2.8)
	_check("3 sn sonra ayni yerde dogar", not boar.dead and boar.hp == 8 and not boar.visual.ash_dissolve.is_playing() and _clip() != &"hurt", boar.global_position.x)


func _check_switch() -> void:
	var full := (load(ROOM) as PackedScene).instantiate()
	room.queue_free()
	await _frames(2)
	add_child(full)
	await _frames(3)
	var list := func() -> Array: return full.get_children().filter(func(n: Node) -> bool: return n is Enemy).map(func(n: Node) -> String: return "domuz" if n is Boar else String(n.name))
	var label := full.get_node("HUDLayer/EnemySwitch") as EnemySwitch
	_check("test odasi tek domuzla acilir", list.call() == ["domuz"] and label.text.contains("domuz"), list.call())
	await _key(KEY_F3)
	_check("F3: domuz + Kormos", list.call().size() == 2 and "domuz" in list.call(), list.call())
	await _key(KEY_F3)
	_check("F3: odanin kendi dusmanlari", list.call().has("Kormos") and list.call().has("Kormos2") and not list.call().has("domuz"), list.call())
	await _key(KEY_F3)
	_check("F3: basa doner", list.call() == ["domuz"], list.call())
	_check("  sinama tuslarinin yazisi tek kisa satir", label.text == "domuz  [F3]   dövüş  [F7]", label.text)
	full.queue_free()


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _frames(2)


# ---------------- Robot ----------------

func _measure() -> void:
	for at: float in [0.0, -0.05, -0.1, -0.15, 0.05]:
		var met := 0
		for i in RUNS:
			met += int(await _parry_run(at, 80.0 + i * 3.0))
		print("robot %d ms: %d / %d" % [int(at * 1000.0), met, RUNS])
	for spread: float in [0.04, 0.07]:
		var met := 0
		for i in RUNS:
			met += int(await _parry_run(randfn(-0.08, spread), 70.0 + i * 3.0))
		print("robot insan gibi (80 ms erken, sapma %d ms): %d / %d" % [int(spread * 1000.0), met, RUNS])
	for every: int in [4, 8, 12, 18, 24, 32]:
		var met := 0
		for i in RUNS * 2:
			await _ready_up(randf_range(70.0, 170.0))
			boar._cooldown = randf_range(0.3, 1.3)
			var frame := 0
			while not _met() and boar.state != Boar.State.PANT:
				if frame % every == 0:
					_press(&"parry")
				elif frame % every == 2:
					_release(&"parry")
				frame += 1
				await _frames(1)
			met += int(_met() and player.health.hp == 5)
		print("ezen, %d ms'de bir: %d / %d" % [roundi(every * 1000.0 / 60.0), met, RUNS * 2])
	for early: int in range(0, 27):
		var over := await _leap_over(early / 60.0)
		var through := await _dash_through(early / 60.0)
		print("temasa %d ms kala: ziplama %s (aralik %d), dash %s" % [roundi(early * 1000.0 / 60.0), "gecer" if over.x == 0.0 else "YER", over.y, "YER" if through < 0 else "gecer, verilen hasar %d" % through])
	await _measure_screen()


## Kaçışını bilen oyuncu: koşudan kaçar ya da karşılar, sonra donma anına kadar vurur. Kaç koşuda ölür, kaç darbe yer
func _measure_fights() -> void:
	await _measure_hugger()
	for way: String in ["zipla", "dash", "parry"]:
		var runs := 0
		var hurts := [0]
		var seconds := 0.0
		for i in 10:
			await _ready_up(randf_range(80.0, 150.0))
			player.health.fill()
			var count := func(hp: int, max_hp: int) -> void: hurts[0] += int(hp < max_hp)
			player.health.changed.connect(count)
			var began := clock
			var tally := [0]
			var on_run := func(s: Boar.State) -> void: tally[0] += int(s == Boar.State.RUN)
			boar.state_changed.connect(on_run)
			boar.respawns = true
			while not boar.dead and clock - began < 40.0:
				if player.health.hp < 2:
					player.health.fill()
				await _fight_step(way)
			runs += tally[0]
			seconds += clock - began
			boar.state_changed.disconnect(on_run)
			player.health.changed.disconnect(count)
			_release_all()
			await _until(func() -> bool: return not boar.dead)
		print("dovus %s: ortalama %.1f sn, %.1f kosu, 10 dovuste %d darbe" % [way, seconds / 10.0, runs / 10.0, hurts[0]])


func _fight_step(way: String) -> void:
	var gap := boar.global_position.x - player.global_position.x
	var toward := &"move_right" if gap > 0.0 else &"move_left"
	if boar.state != Boar.State.HOLD and boar.state != Boar.State.RUN:
		if boar.state == Boar.State.PAW and (absf(gap) > 60.0 or boar._timer < 0.35):
			_release_all()
			await _frames(1)                         # eşelerken üstüne gitmez, kaçışa pay bırakır
		else:
			await _close_on()
		return
	_release_all()
	var lead: float = {"zipla": 0.2, "dash": 0.1, "parry": 0.08}[way]
	var left := _contact_in() if boar.state == Boar.State.RUN else boar._timer + maxf(absf(gap) - data.hit_front - 6.0, 0.0) / data.run_speed
	if left > lead or signf(gap) != boar.facing * -1.0:
		await _frames(1)
		return
	if signf(gap) != player.facing:
		await _hold(toward, 0.03)
	match way:
		"zipla":
			_press(&"jump")
			await _wait(0.1)
			await _until(player.is_on_floor)
			_release(&"jump")
		"dash":
			_press(toward)
			await _tap(&"dash")
			await _until(func() -> bool: return player.state != Player.State.DASH)
			_release(toward)
		"parry":
			await _tap(&"parry")
			await _wait(0.1)


## Yalnız dibine yapışıp vuran oyuncu: domuz ölene dek kaç darbe yer
func _measure_hugger() -> void:
	for i in 4:
		await _ready_up(70.0 + i * 20.0)
		boar.respawns = true
		var hurts := [0]
		var count := func(hp: int, max_hp: int) -> void: hurts[0] += int(hp < max_hp)
		player.health.changed.connect(count)
		var began := clock
		while not boar.dead and clock - began < 40.0:
			if player.health.hp < 2:
				player.health.fill()
			await _close_on()
		print("dibinden ayrilmayan: %.1f sn'de oldurur, darbe %d" % [clock - began, hurts[0]])
		player.health.changed.disconnect(count)
		_release_all()
		await _until(func() -> bool: return not boar.dead)
		await _frames(10)


## Kaçan oyuncuyu kovalar: darbe anında ve eşelemeye başlarken domuz ekranda mıydı
func _measure_screen() -> void:
	var seen := func() -> bool: return absf(boar.global_position.x - player.camera.get_screen_center_position().x) < 240.0 - 10.0
	for gap: float in [100.0, 140.0, 178.0]:
		await _ready_up(gap, 1060.0)
		await _reach(Boar.State.PAW)
		var at_start: bool = seen.call()
		_press(&"move_left")
		await _reach(Boar.State.RUN)
		var at_run: bool = seen.call()
		await _until(func() -> bool: return player.health.hp < 5 or boar.state == Boar.State.PANT)
		_release(&"move_left")
		print("eselerken kacan, %d birimden: eselerken ekranda %s, kosu basinda %s, darbe %d" % [int(gap), at_start, at_run, 5 - player.health.hp])
