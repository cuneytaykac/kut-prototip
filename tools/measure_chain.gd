extends "res://tools/check_chain.gd"
## Kombo zincirinin robot ölçümü (pencere açmaz): beş zincir, yutulan dash, basılı tutma ile kombo, bütün dövüş; zincir açık ve kapalı.
## godot --headless --fixed-fps 60 --path . res://tools/measure_chain.tscn [-- zincir | gec | kayma | basili | aciklar | yuruyus | dovus]   (boşsa hepsi)

const BOAR := "res://scenes/boar.tscn"
const FIGHTS := 20

var hits: Array[Dictionary] = []             ## İsabetler: index, move, at (oyun süresi), tick, who
var _began := 0.0
var _began_tick := 0


func _play() -> void:
	await _open_room()
	player.combat.hit_landed.connect(_on_hit)
	var wanted := OS.get_cmdline_user_args()
	if wanted.is_empty() or "zincir" in wanted:
		for chain: Callable in [_escape_finish, _one_to_other, _parry_smash, _slam_reap, _catch_boar]:
			for on: bool in [true, false]:
				switch.set_on(on)
				await chain.call(on)
	if wanted.is_empty() or "gec" in wanted:
		await _measure_late()
	if wanted.is_empty() or "kayma" in wanted:
		await _measure_slide()
	if wanted.is_empty() or "basili" in wanted:
		await _measure_hold()
	if wanted.is_empty() or "aciklar" in wanted:
		for new: bool in [false, true]:
			hold.set_on(new)
			await _measure_openings("yeni" if new else "bugunku")
	if wanted.is_empty() or "yuruyus" in wanted:
		await _measure_walk()
	if wanted.is_empty() or "dovus" in wanted:
		for on: bool in [true, false]:
			await _measure_fights(on)
	_finish()


func _on_hit(_step: AttackStep) -> void:
	var target: Hurtbox = player.combat._hit_targets.back()
	hits.append({"index": player.combat._index, "move": player.combat.move, "at": clock, "tick": ticks, "who": target.owner})


func _live(path: String, x: float) -> Enemy:
	var enemy := (load(path) as PackedScene).instantiate() as Enemy
	enemy.position = Vector2(x, FLOOR_Y)
	room.add_child(enemy)
	targets.append(enemy)
	return enemy


func _begin() -> void:
	hits.clear()
	strikes.clear()
	_began = clock
	_began_tick = ticks


func _names() -> String:
	var list: PackedStringArray = []
	for s: Dictionary in strikes:
		list.append(["%d" % (s["index"] + 1), "hava", "cakis", "AGIR"][s["move"]])
	return " ".join(list)


## Bir zincirin bütün denemeleri: her satır [tamam mı, süre, gerçek süre, hasar, isabet]
func _report(title: String, on: bool, rows: Array, notes: String) -> void:
	var sums := [0.0, 0.0, 0.0, 0.0, 0.0]
	for row: Array in rows:
		for i in 5:
			sums[i] += float(row[i])
	var n := float(rows.size())
	print("ZINCIR %-18s %-6s tamam %2d/%d  sure %.2f (duraksamayla %.2f)  hasar %.1f  isabet %.1f  | %s" % [title, "acik" if on else "kapali", sums[0], rows.size(), sums[1] / n, sums[2] / n, sums[3] / n, sums[4] / n, notes])


func _row(done: bool, damage: int) -> Array:
	var last: Dictionary = hits.back() if hits else {"at": clock, "tick": ticks}
	return [done, last["at"] - _began, (last["tick"] - _began_tick) / float(FPS), damage, hits.size()]


## Vuruş, vuruş, içinden dash, dönüp vuruş. Basış dash'in içinde ve dash bittikten 2, 5, 9 kare sonra
func _escape_finish(on: bool) -> void:
	for late: int in [-4, 2, 5, 9]:
		var rows: Array = []
		var map := ""
		var orders := {}
		for gap in range(16, 42, 2):
			await _fresh()
			var enemy := _live(KORMOS, SPOT + gap)
			await _until(func() -> bool: return enemy.state == Kormos.State.RAISE)
			_begin()
			await _strike_once()
			await _strike_once()
			await _wait(0.03)
			_press(&"move_right")
			_press(&"dash")
			await _until(func() -> bool: return player.state == Player.State.DASH)
			await _frames(4)
			_release(&"move_right")
			_release(&"dash")
			_press(&"move_left")
			if late >= 0:
				await _until(func() -> bool: return player.state != Player.State.DASH)
				await _frames(late)
			else:
				await _frames(2)
			await _tap(&"attack")
			await _until(func() -> bool: return strikes.size() >= 3)
			_release(&"move_left")               # yön, vuruş çıkana kadar basılı
			await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())
			var landed := hits.size() == 3
			map += "%d%s " % [gap, "+" if landed else "-"]
			orders[_names()] = true
			rows.append(_row(landed and strikes[2]["index"] == 2, 6 - enemy.hp))
		_report("Kac ve Bitir" + (" (dash ici)" if late < 0 else " (+%d kare)" % late), on, rows, "%s mesafe %s" % [orders.keys(), map])


## Kaç ve Bitir, yakından geçilen düşman: vuruş dash bittikten kaç kare sonra çıktı, değdi mi. Aynı resim dururken alınan yol da yazılır
func _measure_late() -> void:
	switch.set_on(true)
	for late in range(0, 9):
		var line := ""
		var landed := 0
		var shown := 0
		for gap: float in [16.0, 18.0, 20.0]:
			await _fresh()
			var enemy := _live(KORMOS, SPOT + gap)
			await _until(func() -> bool: return enemy.state == Kormos.State.RAISE)
			_begin()
			await _strike_once()
			await _strike_once()
			await _wait(0.03)
			_press(&"move_right")
			_press(&"dash")
			await _until(func() -> bool: return player.state == Player.State.DASH)
			await _frames(4)
			_release(&"move_right")
			_release(&"dash")
			_press(&"move_left")
			await _until(func() -> bool: return player.state != Player.State.DASH)
			var ended := ticks
			await _frames(late)
			_press(&"attack")
			await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.STARTUP)
			shown = ticks - ended
			_release(&"attack")
			await _strike_done()
			_release(&"move_left")
			landed += int(hits.size() == 3)
			line += "%d%s " % [gap, "+" if hits.size() == 3 else "-"]
		print("GEC dash'ten %d kare sonra: %d/3 degdi  %s" % [shown, landed, line])


## Dash'ten çıkan üçüncü vuruşta ayak kayması: vuruş resmi değişmeden alınan yol, kare kare
func _measure_slide() -> void:
	for on: bool in [true, false]:
		for case: String in ["donus", "duz", "bos"]:       # bos: düşman uzakta, vuruşun kendi adımı kesilmez
			var turning := case == "donus"
			switch.set_on(on)
			await _fresh()
			var near := _live(KORMOS, SPOT + 26.0)
			if case == "duz":
				_live(KORMOS, SPOT + 118.0).set_physics_process(false)
			await _until(func() -> bool: return near.state == Kormos.State.RAISE)
			_begin()
			await _strike_once()
			await _strike_once()
			await _wait(0.03)
			_press(&"move_right")
			_press(&"dash")
			await _until(func() -> bool: return player.state == Player.State.DASH)
			await _frames(4)
			_release(&"dash")
			if turning:
				_release(&"move_right")
				_press(&"move_left")
			await _tap(&"attack")
			await _until(func() -> bool: return player.state == Player.State.ATTACK)
			var before := player.global_position.x
			var shown := &""
			var slid := {PlayerCombat.Phase.STARTUP: 0.0, PlayerCombat.Phase.ACTIVE: 0.0, PlayerCombat.Phase.RECOVERY: 0.0}
			var line := ""
			while player.state == Player.State.ATTACK:
				var picture := StringName("%s:%d" % [player.visual.clip.clip_name, player.visual.frame])
				var moved := absf(player.global_position.x - before) if shown else 0.0
				if picture == shown:
					slid[player.combat.phase] += moved
				if player.combat.phase != PlayerCombat.Phase.RECOVERY:
					line += "%s %.1f | " % [picture, moved]
				shown = picture
				before = player.global_position.x
				await _frames(1)
			_release_all()
			print("KAYMA %s %s hazirlik %.1f  isabet %.1f  toparlanma %.1f  || %s" % ["acik  " if on else "kapali", case, slid[PlayerCombat.Phase.STARTUP], slid[PlayerCombat.Phase.ACTIVE], slid[PlayerCombat.Phase.RECOVERY], line])


## Birine iki vuruş, ötekine dash, son vuruş
func _one_to_other(on: bool) -> void:
	var rows: Array = []
	var map := ""
	var orders := {}
	for far in range(64, 140, 6):
		await _fresh()
		var first := _live(KORMOS, SPOT + 30.0)
		var second := _live(KORMOS, SPOT + 30.0 + far)
		await _until(func() -> bool: return first.state == Kormos.State.RAISE)
		_begin()
		await _strike_once()
		await _strike_once()
		await _wait(0.03)
		_press(&"move_right")
		_press(&"dash")
		await _until(func() -> bool: return player.state == Player.State.DASH)
		await _frames(5)
		await _tap(&"attack")
		_release(&"dash")
		await _until(func() -> bool: return strikes.size() >= 3)
		_release(&"move_right")
		await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())
		var landed := hits.any(func(h: Dictionary) -> bool: return h["who"] == second)
		map += "%d%s " % [far, "+" if landed else "-"]
		orders[_names()] = true
		rows.append(_row(landed and strikes[2]["index"] == 2, 12 - first.hp - second.hp))
	_report("Birinden Otekine", on, rows, "%s oteki %s birim arkada" % [orders.keys(), map])


## Baltayı karşıla, vuruş tuşunu basılı tut
func _parry_smash(on: bool) -> void:
	var rows: Array = []
	var orders := {}
	for gap in range(20, 36, 2):
		await _fresh()
		var enemy := _live(KORMOS, SPOT + gap) as Kormos
		await _parry_at(enemy, 0.5)
		_begin()
		await _heavy()
		orders[_names()] = true
		rows.append(_row(hits.size() == 2 and strikes.back()["move"] == PlayerCombat.Move.HEAVY, 6 - enemy.hp))
	_report("Karsila ve Indir", on, rows, "%s sure donmadan sonra" % [orders.keys()])


## Zıpla, iki Körmös'ün arasına çak, kombo
func _slam_reap(on: bool) -> void:
	var rows: Array = []
	var orders := {}
	for gap in range(16, 32, 2):
		await _fresh()
		var right := _live(KORMOS, SPOT + gap)
		var left := _live(KORMOS, SPOT - gap - 6)
		_begin()
		var damage := [0]
		for enemy: Enemy in [right, left]:
			enemy.hurtbox.hit_received.connect(func(hit: HitData) -> void: damage[0] += hit.damage)
		_press(&"jump")
		await _wait(0.3)
		_release(&"jump")
		_press(&"move_down")
		await _tap(&"attack")
		_release(&"move_down")
		await _until(func() -> bool: return player.state == Player.State.PLUNGE or player.is_on_floor())
		await _until(func() -> bool: return player.state != Player.State.PLUNGE)
		await _strike_done()
		await _wait(0.05)
		for i in 3:
			await _strike_once()
		orders[_names()] = true
		rows.append(_row(not strikes.is_empty() and strikes.back()["index"] == 2 and hits.back()["index"] == 2, damage[0]))
	_report("Cak ve Bic", on, rows, "%s sure ziplamadan" % [orders.keys()])


## Domuzun içinden dash, peşinden koş, dash ile yetiş, kombo
func _catch_boar(on: bool) -> void:
	var rows: Array = []
	var orders := {}
	for gap in range(120, 176, 8):
		await _fresh(1000.0, -1.0)
		var boar := _live(BOAR, 1000.0 - gap) as Boar
		await _until(func() -> bool: return boar.state == Boar.State.RUN and absf(boar.global_position.x - player.global_position.x) < 60.0)
		await _dash_through(&"move_left")
		var direction := func() -> StringName: return &"move_right" if boar.global_position.x > player.global_position.x else &"move_left"
		_press(direction.call())
		await _until(func() -> bool: return boar.state == Boar.State.PANT)
		await _until(func() -> bool: return player.dash._cooldown_timer <= 0.02 and absf(boar.global_position.x - player.global_position.x) < 105.0)
		_begin()
		_press(&"dash")
		await _until(func() -> bool: return player.state == Player.State.DASH)
		await _frames(5)
		await _tap(&"attack")
		await _until(func() -> bool: return strikes.size() >= 1)
		_release_all()
		await _strike_done()
		for i in 2:
			await _strike_once()
		orders[_names()] = true
		rows.append(_row(hits.size() == 3 and strikes.back()["index"] == 2 and player.health.is_full(), 8 - boar.hp))
	_report("Pesinden Yetis", on, rows, "%s sure ikinci dash'ten" % [orders.keys()])


# ---------------- Basılı tutma ile kombo ----------------

## Vurulan hep 25 birim önde durur; süre ilk basıştan son isabete
## Yanında duran, ölmeyen düşmana: tek tur ve 20 sn art arda. Erken basan: tuşa son vuruşun toparlanmasında yeniden basar
func _measure_hold() -> void:
	switch.set_on(true)
	for new: bool in [false, true]:
		hold.set_on(new)
		for item: Array in [["kombo 1-2-3", 3, false, false], ["basili 1-agir", 0, true, false], ["basili 1-agir, erken basan", 0, true, true], ["1-2-agir, erken basan", 1, true, true], ["1-2-3-agir, erken basan", 2, true, true]]:
			await _fresh()
			var enemy := _stand(player.global_position.x + 25.0)
			var follow := func() -> void: enemy.global_position.x = player.global_position.x + 25.0
			get_tree().physics_frame.connect(follow)
			await _frames(2)
			_begin()
			var single: Array = []
			var tour := 0
			while clock - _began < 20.0:
				for i: int in item[1]:
					await _strike_once()
				if item[2]:
					var before := strikes.size()
					_press(&"attack")
					await _until(func() -> bool: return strikes.size() >= before + 2 and player.combat.move == PlayerCombat.Move.HEAVY and player.combat.in_recovery())
					_release(&"attack")
				if single.is_empty():
					single = [hits.back()["at"] - _began, (hits.back()["tick"] - _began_tick) / float(FPS), 999 - enemy.hp]
				tour += 1
				if item[2] and not item[3]:
					await _until(func() -> bool: return not player.combat.is_attacking())
				else:
					await _until(func() -> bool: return player.combat._phase_timer <= 0.18)
			var time := clock - _began
			var real := (ticks - _began_tick) / float(FPS)
			get_tree().physics_frame.disconnect(follow)
			var damage := 999 - enemy.hp
			print("BASILI %-8s %-28s tek: %d hasar, %.2f sn (duraksamayla %.2f)  | art arda: saniyede %.2f hasar (duraksamayla %.2f), tur %.2f sn" % ["yeni" if new else "bugunku", item[0], single[2], single[0], single[1], damage / time, damage / real, time / tour])


# ---------------- Basılı tutma düşmanın açığına sığar mı ----------------

## Son vuruş (ağır vuruş ya da kombonun üçüncüsü) indiğinde düşmanın açığından ne kaldığı. Domuzdan kaçınca ona kadar koşulur;
## "ikinci dash": beklemesi dolunca dash'le yetişilir, tuşa dash sürerken basılır
func _measure_openings(rule: String) -> void:
	for item: Array in [["Kormos parry", KORMOS, &"parry"], ["domuz parry", BOAR, &"parry"], ["domuz dash, kosup", BOAR, &"dash"], ["domuz dash, ikinci dash", BOAR, &"dash2"], ["domuz ziplama, kosup", BOAR, &"jump"]]:
		for combo: bool in [false, true]:
			if combo and rule == "yeni":
				continue                         # kombo iki kuralda aynı
			var fits := 0
			var landed := 0
			var hurt := 0
			var spare: Array[float] = []
			var after: Array[float] = []
			var gaps := range(20, 36, 2) if item[1] == KORMOS else range(100, 164, 8)
			for gap: int in gaps:
				await _fresh(1000.0, -1.0)
				var enemy := _live(item[1], 1000.0 - gap)
				enemy.hp = 99
				await _open_up(enemy, item[2])
				var opened := clock
				if item[2] != &"parry":
					await _reach(enemy, item[2] == &"dash2")
				_begin()
				var last := func() -> bool: return hits.any(func(h: Dictionary) -> bool: return h["index"] == 2 if combo else h["move"] == PlayerCombat.Move.HEAVY)
				var left := 0.0
				if not combo:
					_press(&"attack")
				var next := 0
				for i in 150:
					if last.call():
						break
					if combo and strikes.size() <= next and next < 3 and (next == 0 or player.combat.in_recovery()):
						_press(&"attack") if i % 4 < 2 else _release(&"attack")
					elif combo:
						_release(&"attack")
						next = strikes.size()
					left = enemy.get("_timer") if _is_open(enemy) else -1.0
					await _frames(1)
				_release_all()
				hurt += int(not player.health.is_full())
				if last.call():
					landed += 1
					after.append(hits.back()["at"] - opened)
					if left > 0.0:
						fits += 1
						spare.append(left)
			print("ACIK %-8s %-24s %-5s aciga sigdi %d/8, degdi %d/8  acik basladiktan %.2f-%.2f sn sonra  kalan en az %.2f sn  darbe %d" % [rule, item[0], "kombo" if combo else "agir", fits, landed, after.min() if after else 0.0, after.max() if after else 0.0, spare.min() if spare else 0.0, hurt])


## Düşmanın açığını doğurur
func _open_up(enemy: Enemy, how: StringName) -> void:
	if enemy is Kormos:
		await _parry_at(enemy as Kormos, 0.5)
		return
	var boar := enemy as Boar
	var near := func(distance: float) -> bool: return boar.state == Boar.State.RUN and absf(boar.global_position.x - player.global_position.x) < distance
	match how:
		&"parry":
			await _until(near.bind(72.0))
			await _tap(&"parry")
			await _until(func() -> bool: return player.parry.frozen or player.state == Player.State.HURT)
			await _until(func() -> bool: return not player.parry.frozen)
			return
		&"jump":
			await _until(near.bind(110.0))
			_press(&"jump")
			await _wait(0.25)
			_release(&"jump")
		_:
			await _until(near.bind(60.0))
			await _dash_through(&"move_left")
	await _until(func() -> bool: return boar.state in [Boar.State.SKID, Boar.State.PANT])


## Domuza döner, vuruş menziline kadar koşar
func _reach(enemy: Enemy, by_dash: bool) -> void:
	await _until(player.is_on_floor)
	var toward: StringName = &"move_right" if enemy.global_position.x > player.global_position.x else &"move_left"
	var gap := func() -> float: return absf(enemy.global_position.x - player.global_position.x)
	_press(toward)
	if by_dash:
		await _until(func() -> bool: return player.dash._cooldown_timer <= 0.02 and gap.call() < 105.0)
		_press(&"dash")
		await _until(func() -> bool: return player.state == Player.State.DASH)
		await _frames(5)
	else:
		for i in 120:
			if gap.call() < 40.0:
				break
			await _frames(1)
	_release_all()


func _is_open(enemy: Enemy) -> bool:
	var now: int = enemy.get("state")
	return now == Kormos.State.STAGGER if enemy is Kormos else now in [Boar.State.SKID, Boar.State.PANT, Boar.State.STAGGER]


## Yürürken basılı tutma: hazırlık ve ağır vuruşun kalkışı görünürken alınan yol
func _measure_walk() -> void:
	for item: Array in [[false, 0.0], [true, 0.15], [true, 0.083], [true, 0.05], [true, 0.034]]:
		hold.set_on(item[0])
		var usual := player._animator.walk_windup_time
		player._animator.walk_windup_time = item[1]
		await _fresh(830.0)
		_press(&"move_right")
		await _frames(5)
		_press(&"attack")
		await _until(func() -> bool: return player.combat.is_attacking())
		var began := player.global_position.x
		var sums := {}
		var line := ""
		var before := began
		for i in 90:
			if player.combat.move == PlayerCombat.Move.HEAVY and player.combat.phase == PlayerCombat.Phase.ACTIVE:
				break
			var clip := player.visual.clip.clip_name
			sums[clip] = sums.get(clip, 0.0) + absf(player.global_position.x - before)
			line += "%s:%d " % [clip, player.visual.frame]
			before = player.global_position.x
			await _frames(1)
		_release_all()
		print("YURUYUS %s duruş %.3f  hazirlikta kayma %.1f, kalkista %.1f, toplam yol %.1f  || %s" % ["yeni   " if item[0] else "bugunku", item[1], sums.get(&"heavy_windup", 0.0), sums.get(&"heavy", 0.0), before - began, line])
		player._animator.walk_windup_time = usual


# ---------------- Bütün dövüş ----------------

## F7'deki düzen. Robot yakındakine kombo yapar, kalkan baltanın ve koşan domuzun içinden dash atar, dönüp vurur
func _measure_fights(on: bool) -> void:
	switch.set_on(on)
	var clean := 0                           # darbesiz biten dövüş
	var sum := {"sure": 0.0, "darbe": 0, "ucuncu": 0, "vurus": 0, "isabet": 0, "dash basis": 0, "yutulan": 0, "darbeyle kesilen": 0, "dash ardi vurus": 0, "bitmeyen": 0}
	for fight in FIGHTS:
		seed(100 + fight)
		await _fresh(830.0)
		player.health.max_hp = 99
		player.health.fill()
		hits.clear()
		_live(BOAR, 1070.0)
		for x: float in [930.0, 958.0, 1000.0]:
			_live(KORMOS, x)
		var until := {}                      # tuş → bırakılacağı kare
		var pressed := -1                    # sonucu beklenen dash basışı
		var whole := 0                       # o andaki can
		var next_dash := 0
		var next_hit := 0
		var turn := false
		var began := clock
		dashes = 0
		while clock - began < 60.0:
			var alive := targets.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not (e as Enemy).dead)
			if alive.is_empty():
				break
			for key: StringName in until.keys():
				if ticks >= until[key]:
					_release(key)
					until.erase(key)
			if pressed >= 0 and (dashes > 0 or ticks - pressed > 24):
				if dashes == 0:
					sum["yutulan" if player.health.hp == whole else "darbeyle kesilen"] += 1
				pressed = -1
			var near: Enemy = alive[0]
			var threat: Enemy = null
			for enemy: Enemy in alive:
				var gap := enemy.global_position.x - player.global_position.x
				if absf(gap) < absf(near.global_position.x - player.global_position.x):
					near = enemy
				if enemy is Kormos and enemy.state in [Kormos.State.RAISE, Kormos.State.HOLD] and enemy._swing_time() > 0.38 and absf(gap) < 46.0 and gap * enemy.facing < 0.0:
					threat = enemy
				if enemy is Boar and enemy.state == Boar.State.RUN and absf(gap) < 80.0 and gap * enemy.facing < 0.0:
					threat = enemy
			var side := signf(near.global_position.x - player.global_position.x)
			var toward := &"move_right" if side > 0.0 else &"move_left"
			var away := &"move_left" if side > 0.0 else &"move_right"
			if player.state == Player.State.DASH:
				if player.dash._timer < 0.1 and not turn:
					turn = true
					_release_all()
					until.clear()
					_press(toward)
					until[toward] = ticks + 8
					_press(&"attack")
					until[&"attack"] = ticks + 3
					sum["dash ardi vurus"] += 1
			elif threat and ticks >= next_dash and player.dash._cooldown_timer <= 0.0:
				var through := &"move_right" if threat.global_position.x > player.global_position.x else &"move_left"
				_release(&"move_left" if through == &"move_right" else &"move_right")
				_press(through)
				until[through] = ticks + 10
				_press(&"dash")
				until[&"dash"] = ticks + 3
				sum["dash basis"] += 1
				pressed = ticks
				whole = player.health.hp
				dashes = 0
				turn = false
				next_dash = ticks + 28
			elif absf(near.global_position.x - player.global_position.x) > 32.0 and not player.combat.is_attacking():
				_release(away)
				_press(toward)
				until[toward] = ticks + 2
			elif ticks >= next_hit and pressed < 0 and absf(near.global_position.x - player.global_position.x) < 48.0 and (player.combat.in_recovery() or not player.combat.is_attacking()):
				if player.facing != side:
					_press(toward)
					until[toward] = ticks + 3
				_press(&"attack")
				until[&"attack"] = ticks + 3
				next_hit = ticks + randi_range(8, 15)
			await _frames(1)
		sum["sure"] += clock - began
		clean += int(player.health.is_full())
		sum["bitmeyen"] += int(clock - began >= 60.0)
		sum["darbe"] += 99 - player.health.hp
		sum["vurus"] += strikes.size()
		sum["isabet"] += hits.size()
		sum["ucuncu"] += strikes.filter(func(s: Dictionary) -> bool: return s["index"] == 2 and s["move"] == PlayerCombat.Move.COMBO).size()
	var line := ""
	for key: String in sum:
		line += "%s %.1f  " % [key, sum[key] / float(FIGHTS)]
	print("DOVUS %s (%d dovusun ortalamasi, darbesiz %d)  %s" % ["acik" if on else "kapali", FIGHTS, clean, line])
	player.health.max_hp = 5
