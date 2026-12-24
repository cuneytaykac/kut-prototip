extends "res://tools/check_boar.gd"
## Ateş Damgası denetimi (pencere açmaz). Çalıştırma koşulu check_kormos.gd ile aynı.
## godot --headless --fixed-fps 60 --path . res://tools/check_damga.tscn [-- olc | iz]   (olc: öldürme süreleri; iz: dash ateşinin kare kare özeti)

const OPEN_X := 850.0                ## Üstü açık düzlük (784–1108)
const FIRE := "res://data/damga/fire_dash.tres"

var slots: DamgaSlots
var label: DamgaSwitch
var damga: Damga
var rules: FireSettings


func _play() -> void:
	room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if node is Enemy or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	add_child(room)
	parry = player.parry
	slots = room.get_node("Damga") as DamgaSlots
	label = slots.get_node("Layer/Switch") as DamgaSwitch
	damga = load(FIRE) as Damga
	rules = damga.settings as FireSettings
	await _frames(5)
	await _mode(DamgaSwitch.MODES.find("yalnız dash"))
	if "olc" in OS.get_cmdline_user_args():
		await _measure_dash_only()
	elif "iz" in OS.get_cmdline_user_args():
		await _switch(true)
		print("atesin ozeti: %s" % hash(await _record_fire()))
	else:
		await _run_checks()
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _run_checks() -> void:
	await _check_switch_key()
	await _check_same_dash()
	await _check_trail()
	await _check_freeze()
	await _check_player_safe()
	await _check_kormos_burn()
	await _check_boar_burn()
	await _check_reignite()
	await _check_flames()
	await _check_air()
	await _check_edges()
	await _check_death_leaves_nothing()
	await _check_scorch()
	await _check_figure_light()
	await _check_clear()
	await _check_modes()
	await _check_same_swings()
	await _check_combo_burn()
	await _check_heavy_wall()
	await _check_wall_edges()
	await _check_burn_strength()
	await _check_shared_fire_stage()
	await _check_sword_clear()
	_check_mark()
	_check_spots()
	_check_main_game()


# ---------------- Yardımcılar ----------------

func _switch(on: bool) -> void:
	if label.is_on() != on:
		await _key(KEY_F4)


func _rest(x: float, y: float = FLOOR_Y, facing: float = 1.0) -> void:
	_release_all()
	await _until(func() -> bool: return _trails().is_empty())
	player.combat.end(false)
	player.state = Player.State.MOVE
	player.place_at(Vector2(x, y))
	player.velocity = Vector2.ZERO
	player.health.fill()
	player.facing = facing
	player._iframe_timer = 0.0
	await _frames(40)                # çift basış ve bekleme sönsün


func _dash(direction: StringName = &"move_right") -> void:
	await _dash_toward(direction)


func _trails() -> Array[FireTrail]:
	var list: Array[FireTrail] = []
	for node: Node in room.get_children():
		if node is FireTrail and not node.is_queued_for_deletion():
			list.append(node as FireTrail)
	return list


## Yanan gözlerin dünyadaki [sol, sağ, zemin] aralığı; satır satır
func _hot_spans(trail: FireTrail) -> Array[Vector3]:
	var spans: Array[Vector3] = []
	for ground: float in trail._rows:
		var first := INF
		var last := -INF
		for i in FlameRow.CELLS:
			if trail._rows[ground].born[i] >= 0.0:
				first = minf(first, trail._origin + i * FireTrail.CELL)
				last = maxf(last, trail._origin + (i + 1) * FireTrail.CELL)
		spans.append(Vector3(first, last, ground))
	return spans


func _burn_of(enemy: Enemy) -> EnemyBurn:
	return enemy.get_node_or_null(EnemyBurn.NODE_NAME) as EnemyBurn


# ---------------- Açma kapama ----------------

func _check_switch_key() -> void:
	_check("baslangicta kapali", not label.is_on() and slots.get_child_count() == 2 and label.text.begins_with("Ateş Damgası: kapalı"), label.text)
	_check("  kilicta isaret yok", player.visual.layer_node(&"blade").material == null and player.visual.layer_node(&"sword").material == null)
	await _rest(OPEN_X)
	await _dash()
	await _frames(20)
	_check("  dash iz birakmaz", _trails().is_empty())
	await _switch(true)
	_check("F4 acar", label.is_on() and label.text.begins_with("Ateş Damgası: açık"), label.text)
	_check("  kilicta isaret var", player.visual.layer_node(&"blade").material != null and player.visual.layer_node(&"sword").material != null)
	await _switch(false)
	await _frames(2)
	_check("F4 kapatir: etki dugumu ve isaret kalmaz", not label.is_on() and slots.get_child_count() == 2 and player.visual.layer_node(&"blade").material == null)


## Yol, hız, süre, dokunulmazlık ve bekleme kare kare aynı
func _check_same_dash() -> void:
	var runs: Array[Array] = []
	for on: bool in [false, true]:
		await _switch(on)
		await _rest(OPEN_X)
		var log: Array = []
		_press(&"move_right")
		_press(&"dash")
		for i in 70:
			await get_tree().physics_frame
			if i == 3:
				_release(&"dash")
				_release(&"move_right")
			if i == 30:
				_press(&"dash")
			if i == 34:
				_release(&"dash")
			log.append([player.global_position, player.velocity, player.state, player.is_invulnerable(), snappedf(maxf(player.dash._cooldown_timer, 0.0), 0.0001)])
		runs.append(log)
	var dashed := runs[0].filter(func(entry: Array) -> bool: return entry[2] == Player.State.DASH).size()
	_check("dash acikken ve kapaliyken kare kare ayni", runs[0] == runs[1] and dashed >= 8, "%d kare dash" % dashed)


# ---------------- İz ----------------

func _check_trail() -> void:
	await _switch(true)
	await _rest(OPEN_X)
	var from := player.global_position.x
	await _dash()
	var to := player.global_position.x
	var trail := _trails()[0]
	await _wait(0.35)
	var spans := _hot_spans(trail)
	_check("iz dash boyunca, tek zeminde", spans.size() == 1 and spans[0].z == FLOOR_Y and absf(spans[0].x - from) < 16.0 and absf(spans[0].y - to) < 16.0, [from, to, spans])
	var holes := 0
	for i in range(int((spans[0].x - trail._origin) / FireTrail.CELL), int((spans[0].y - trail._origin) / FireTrail.CELL)):
		holes += int(trail._rows[FLOOR_Y].born[i] < 0.0)
	_check("  arada bosluk yok", holes == 0, holes)
	var born: float = clock - (trail._age - Array(trail._rows[FLOOR_Y].born).filter(func(at: float) -> bool: return at >= 0.0).min())
	await _until(func() -> bool: return not is_instance_valid(trail) or not trail._rows[FLOOR_Y].back.is_burning())
	var life := clock - born
	_check("iz ~1,5 sn yanar", life > rules.burn_time - 0.05 and life < rules.burn_time + 0.3, life)
	await _wait(2.0)                 # son korlar düşene dek durur
	_check("  sonra dugumu silinir", _trails().is_empty())


## Parry donması ve vuruş duraksaması: zaman durunca iz de durur
func _check_freeze() -> void:
	await _rest(OPEN_X)
	await _dash()
	await _wait(0.2)
	var age := _trails()[0]._age
	Engine.time_scale = 0.0
	await _frames(30)
	var after := _trails()[0]._age
	Engine.time_scale = 1.0
	_check("donmada iz yaslanmaz", absf(after - age) < 0.02, after - age)


func _check_player_safe() -> void:
	await _rest(OPEN_X)
	await _dash()
	await _hold(&"move_left", 0.15)
	var hurt := player.health.hp
	await _wait(1.2)
	_check("ciraga zarar vermez", player.health.hp == hurt and hurt == player.health.max_hp, player.health.hp)


# ---------------- Düşman ----------------

## Körmös'ün hamlesi: açık ve kapalı aynı anlarda, aynı yerde
func _check_kormos_burn() -> void:
	var logs: Array[Array] = []
	var paths: Array[Array] = []
	for on: bool in [false, true]:
		await _switch(on)
		await _rest(OPEN_X - 32.0)
		kormos = _add("res://scenes/kormos.tscn", OPEN_X + 6.0) as Kormos
		var log: Array = []
		var hits: Array = []
		var begin := clock
		kormos.state_changed.connect(func(s: Kormos.State) -> void: log.append([Kormos.State.keys()[s], snappedf(clock - begin, 0.001)]))
		await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
		await _wait(0.1)
		await _dash()
		var hp := kormos.hp
		var path: Array = []
		for i in 150:
			await get_tree().physics_frame
			if kormos.hp != hp:
				hits.append([hp - kormos.hp, clock])
				hp = kormos.hp
			path.append(snappedf(kormos.global_position.x, 0.01))
		logs.append(log)
		paths.append(path)
		if on:
			_check("Kormos: 1 + 1 + 1 hasar", hits.size() == 3 and hits.all(func(hit: Array) -> bool: return hit[0] == 1) and kormos.hp == 3, hits)
			_check("  1. ve 2. saniyede", hits.size() == 3 and _near(hits[1][1] - hits[0][1], rules.hit_interval) and _near(hits[2][1] - hits[0][1], rules.hit_interval * 2.0))
			await _wait(0.8)
			_check("  ayni iz bir daha tutusturmaz", kormos.hp == 3, kormos.hp)
			_check("  yanan dugum silinir", _burn_of(kormos) == null)
		kormos.free()
	_check("  itilmez: yeri kapaliyken ile ayni", paths[0] == paths[1], paths[1][-1])
	_check("  hamlesi kesilmez: gecisler kapaliyken ile ayni", logs[0].slice(0, 5) == logs[1].slice(0, 5) and logs[0].size() >= 5, logs[1].slice(0, 5))


## Koşan domuz izin üstünden geçer: tutuşur ama hızı, demiri ve koşusu aynı kalır
func _check_boar_burn() -> void:
	await _switch(true)
	for broken: bool in [false, true]:
		await _rest(880.0)
		boar = _add("res://scenes/boar.tscn", 1000.0) as Boar
		data = boar.stats as BoarStats
		boar._iron_broken = broken
		await _until(func() -> bool: return boar.state == Boar.State.PAW)
		await _wait(0.25)
		await _dash(&"move_left")
		player._iframe_timer = 9.0
		await _until(func() -> bool: return boar.state == Boar.State.RUN)
		var slowest := INF
		var lit := false
		while boar.state == Boar.State.RUN:
			await get_tree().physics_frame
			if boar.state == Boar.State.RUN:
				slowest = minf(slowest, absf(boar.velocity.x))
			lit = lit or (boar.state == Boar.State.RUN and boar.hp < 8)
		_check("domuz%s: kosarken tutusur, hizi dusmez" % (" (demirsiz)" if broken else ""), lit and slowest >= data.run_speed - 0.1 and boar.state == Boar.State.SKID, [slowest, Boar.State.keys()[boar.state]])
		await _wait(2.0)
		_check("  toplam 3 hasar%s" % (", kirik demir ek hasar getirmez" if broken else ", demiri kirilmaz"), boar.hp == 5 and boar._iron_broken == broken and not boar._breaking, boar.hp)
		boar.free()


## Art arda dash: yanarken yeniden tutuşmaz, sönünce tutuşur
func _check_reignite() -> void:
	await _rest(OPEN_X)
	kormos = _add("res://scenes/kormos.tscn", OPEN_X + 30.0) as Kormos
	kormos.set_physics_process(false)
	kormos.hp = 50
	var hits: Array[float] = []
	var lit := 0
	var hp := kormos.hp
	var was_burning := false
	var end := clock + 5.0
	var side := &"move_right"
	while clock < end:
		if player.state == Player.State.MOVE and player.dash._cooldown_timer <= 0.0:
			_press(side)
			_press(&"dash")
			await _frames(2)
			_release(side)
			_release(&"dash")
			side = &"move_left" if side == &"move_right" else &"move_right"
		await get_tree().physics_frame
		var burning := _burn_of(kormos) != null and _burn_of(kormos).is_burning()
		lit += int(burning and not was_burning)
		was_burning = burning
		if kormos.hp != hp:
			hits.append(clock)
			hp = kormos.hp
	var most := 0                    # herhangi 1,9 sn içinde en çok kaç vuruş
	for first: float in hits:
		most = maxi(most, hits.filter(func(at: float) -> bool: return at >= first and at < first + 1.9).size())
	_check("art arda dash: yanarken yeniden tutusmaz", lit >= 2 and lit <= 3 and most <= 3 and 50 - hp <= lit * rules.hit_count, [lit, 50 - hp, most])
	kormos.free()


## Alev süresi ve biçimi; domuzun bütün hâllerinde gövdede yerinde durması
func _check_flames() -> void:
	await _rest(OPEN_X)
	kormos = _add("res://scenes/kormos.tscn", OPEN_X + 100.0) as Kormos
	kormos.set_physics_process(false)
	await _frames(3)
	EnemyBurn.ignite(kormos, rules)
	var burn := _burn_of(kormos)
	var begin := clock
	var full := 0.0
	var low := 0.0
	while burn.is_burning():
		await _frames(1)
		var power := burn.power
		if power >= 0.999:
			full = clock - begin
		if power > 0.0:
			low = clock - begin
	_check("alev dusmanda 2,0 sn: 1,5 sn tam boy, sonra alcalir", _near(low, rules.body_burn_time) and _near(full, rules.body_burn_time - rules.body_fade_time), [full, low])
	kormos.free()
	for case: String in ["kosu", "kirik demir", "parry", "agir vurus"]:
		await _rest(870.0)
		boar = _add("res://scenes/boar.tscn", 1000.0) as Boar
		boar.hp = 50
		if case == "kirik demir":
			boar._iron_broken = true
			boar.visual._material.set_shader_parameter(&"broken", true)
		await _until(func() -> bool: return boar.state == Boar.State.PAW)
		player._iframe_timer = 99.0
		var seen: Dictionary[String, bool] = {}
		var step := 0.0
		var gap := 0.0
		var missing := 0
		for round in 2:
			EnemyBurn.ignite(boar, rules)
			burn = _burn_of(boar)
			var before: PackedVector2Array = []
			var side := burn._side
			while burn.is_burning():
				if case == "parry" and boar.state == Boar.State.RUN and not boar._iron_broken:
					boar.parried(player, parry.settings)
				elif case == "agir vurus" and boar.state == Boar.State.PANT:
					var hit := HitData.create(1, 1.0, 0.0, 0.0)
					hit.crushing = true
					boar.take_hit(hit)
				await _frames(1)
				seen[Boar.State.keys()[boar.state]] = true
				var now: PackedVector2Array = []
				var spots := burn._spots()
				for i in burn.points.size():
					now.append(burn.points[i])
					gap = maxf(gap, now[i].distance_to(spots[i]))
					missing += int(spots[i] == Vector2.ZERO)
					if before.size() == burn.points.size() and burn._side == side:
						step = maxf(step, now[i].distance_to(before[i]))
				before = now
				side = burn._side
			await _until(func() -> bool: return _burn_of(boar) == null)
		_check("domuz (%s): alevler govdede kalir" % case, gap <= EnemyBurn.LEAP and missing == 0 and seen.has("RUN") and (seen.has("STAGGER") or case in ["kosu", "kirik demir"]), ["adim %.1f, geride %.1f birim" % [step, gap], ",".join(seen.keys())])
		boar.free()


# ---------------- Zemin ----------------

func _check_air() -> void:
	await _rest(OPEN_X + 60.0)
	_press(&"jump")
	await _wait(0.2)
	var height := FLOOR_Y - player.global_position.y
	await _dash()
	_release(&"jump")
	var trail := _trails()[0]
	await _wait(0.45)
	var spans := _hot_spans(trail)
	_check("havada dash: ates alttaki zemine duser", height > 20.0 and spans.size() == 1 and spans[0].z == FLOOR_Y and spans[0].y - spans[0].x > 50.0, [height, spans])
	# Odanın dışı: altta zemin yok
	await _rest(OPEN_X)
	player.set_physics_process(false)
	var spot := Vector2(1700.0, 100.0)
	trail = FireTrail.new()
	trail.settings = rules
	trail.position = spot
	room.add_child(trail)
	for i in 20:
		trail.pour(spot + Vector2(i, 0.0), Vector2.ZERO)
	trail.finish()
	await _wait(1.5)
	_check("  altta zemin yoksa kaybolur", not is_instance_valid(trail))
	player.set_physics_process(true)


func _check_edges() -> void:
	# Duvarın dibi: bloğun yüzü 1108
	await _rest(1080.0)
	await _dash()
	await _wait(0.4)
	var spans := _hot_spans(_trails()[0])
	_check("duvar dibinde iz duvarin icine girmez", spans.size() == 1 and spans[0].z == FLOOR_Y and spans[0].y <= 1110.0, spans)
	# Odanın sağ ucu 1440
	await _rest(1400.0)
	await _dash()
	await _wait(0.4)
	spans = _hot_spans(_trails()[0])
	_check("oda ucunda iz odada kalir", spans.size() == 1 and spans[0].y <= 1442.0, spans)
	# Basamaktan (816–864, üstü 136) köprüye (896–1024): araya düşen, aşağıdaki zeminde yanar
	await _rest(836.0, 136.0)
	await _dash()
	await _wait(0.6)
	var good := true
	spans = _hot_spans(_trails()[0])
	for span: Vector3 in spans:
		good = good and (span.z == FLOOR_Y or (span.z == 136.0 and span.x >= 813.0 and span.y <= 1027.0))
	var gap := 0
	var trail := _trails()[0]
	for i in FlameRow.CELLS:
		var x := trail._origin + (i + 0.5) * FireTrail.CELL
		if trail._rows.has(136.0) and trail._rows[136.0].born[i] >= 0.0 and x > 866.0 and x < 894.0:
			gap += 1
	_check("bosluktan gecen dash: iz havada durmaz, alttaki zemine duser", good and gap == 0 and spans.size() == 2, spans)


# ---------------- Yanık iz, ışık, kül ----------------

func _extras() -> Array[Node]:
	return room.find_children("*", "Node2D", true, false).filter(func(node: Node) -> bool: return node is GroundMark or node is LivingTrail or node is HeatHaze or node is RimLight or node is BurningBody)


func _check_scorch() -> void:
	await _rest(OPEN_X)
	await _dash()
	await _wait(0.4)
	var marks := _extras().filter(func(node: Node) -> bool: return node is GroundMark)
	_check("iz zeminde yanik birakir", marks.size() == 1 and (marks[0] as GroundMark).global_position.y == FLOOR_Y, marks.size())
	var trail := _trails()[0] as LivingTrail
	_check("  dalga dash'in ucunda patlar", trail._burst_age > 0.0 and absf(trail._burst_x - player.global_position.x) < 26.0, [trail._burst_age, trail._burst_x, player.global_position.x])
	await _until(func() -> bool: return _trails().is_empty())
	_check("  ates sonunce yanik kalir", is_instance_valid(marks[0]))
	await _wait(2.6)
	_check("  sonra soguyup silinir", not is_instance_valid(marks[0]))


## Işık figüre vurur ve söner, göz ışığına karışmaz; yanarken ölen kor kor dağılır
func _check_figure_light() -> void:
	await _rest(OPEN_X)
	boar = _add("res://scenes/boar.tscn", OPEN_X + 60.0) as Boar
	boar.set_physics_process(false)
	boar.hp = 2
	boar.respawns = false
	await _dash()
	await _wait(0.4)
	var rims := _extras().filter(func(node: Node) -> bool: return node is RimLight)
	_check("ates isigi ciraga ve domuza vurur", rims.size() == 2 and rims.all(func(rim: RimLight) -> bool: return rim.is_lit()), rims.size())
	_check("  goz isiginin altinda", boar.visual.eye_glow.get_index() > 0 and boar.visual.body.get_child(0) is RimLight)
	await _until(func() -> bool: return boar.dead)
	await _wait(0.2)
	_check("  yanarken olenin kulu kor sinirli", boar.visual.ash_dissolve._material.shader == BurningBody.EMBER_ASH)
	await _wait(3.4)
	_check("  olen domuzdan bir sey kalmaz, isik soner", not is_instance_valid(boar) and rims.all(func(rim: Variant) -> bool: return not is_instance_valid(rim) or not (rim as RimLight).is_lit()))


# ---------------- Ölüm, toplama ----------------

func _check_death_leaves_nothing() -> void:
	# İlk dokunuşta ölen: ikinci hasar gelmez, dirilince tam can
	await _rest(OPEN_X)
	kormos = _add("res://scenes/kormos.tscn", OPEN_X + 34.0) as Kormos
	kormos.set_physics_process(false)
	kormos.respawns = true
	kormos.hp = 1
	await _dash()
	await _until(func() -> bool: return kormos.dead)
	var died := clock
	await _wait(0.15)
	await _until(func() -> bool: return _burn_of(kormos) == null or _burn_of(kormos).power <= 0.0)
	_check("ates oldurur; alev kulle birlikte soner", kormos.dead and clock - died > 0.35 and clock - died < 0.6, clock - died)
	await _wait(1.6)
	_check("  yanan dugum silinir", _burn_of(kormos) == null)
	await _until(func() -> bool: return not kormos.dead)
	await _wait(2.2)
	_check("  dirilince tam can, artik hasar yok", kormos.hp == kormos.max_hp, kormos.hp)
	kormos.free()
	# Yanarken kılıçla ölen
	await _rest(OPEN_X)
	kormos = _add("res://scenes/kormos.tscn", OPEN_X + 34.0) as Kormos
	kormos.set_physics_process(false)
	kormos.respawns = false
	await _dash()
	await _until(func() -> bool: return kormos.hp == 5)
	kormos.take_hit(HitData.create(9, 1.0, 0.0, 0.0))
	await _wait(3.8)
	_check("yanarken kilicla olen: dugum ve iz kalmaz", not is_instance_valid(kormos) and _trails().is_empty())
	# Koşarken yanıp ölen domuz
	await _rest(880.0)
	boar = _add("res://scenes/boar.tscn", 1000.0) as Boar
	boar.respawns = false
	await _until(func() -> bool: return boar.state == Boar.State.PAW)
	await _wait(0.25)
	boar.hp = 1
	await _dash(&"move_left")
	player._iframe_timer = 9.0
	await _until(func() -> bool: return boar.dead)
	await _frames(1)
	_check("kosarken yanip olen domuz kayarak dagilir", absf(boar.velocity.x) > 100.0, boar.velocity.x)
	await _wait(2.0)
	_check("  geride bir sey kalmaz", not is_instance_valid(boar))


func _check_clear() -> void:
	await _rest(OPEN_X)
	await _dash()
	await _wait(0.2)
	Events.room_entered.emit("deneme", "")
	await _frames(2)
	_check("oda degisince iz toplanir", _trails().is_empty())
	await _rest(OPEN_X)
	await _dash()
	await _wait(0.2)
	await _switch(false)
	await _frames(2)
	_check("kapatinca iz ve butun ekleri toplanir", _trails().is_empty() and _extras().is_empty(), _extras())


# ---------------- Kılıçtaki ateş ----------------

func _mode(wanted: int) -> void:
	while label.mode != wanted:
		await _key(KEY_F5)


func _flames() -> Array[Node]:
	return room.get_children().filter(func(node: Node) -> bool: return node is FlameCrescent or node is FlameFan or node is FlameSurge)


func _fire_stage() -> FireStage:
	return slots.get_node_or_null(FireStage.NODE_NAME) as FireStage


## Duran Körmös, çırağın gap kadar önünde
func _dummy_kormos(gap: float, hp: int = 6) -> void:
	kormos = _add("res://scenes/kormos.tscn", player.global_position.x + gap) as Kormos
	kormos.set_physics_process(false)
	kormos.respawns = false
	kormos.hp = hp
	await _frames(3)


## Yalnız ağır vuruş: basılı tutmanın önündeki ilk vuruş olmadan
func _only_heavy() -> void:
	player.combat.start_heavy(player.facing)
	player.state = Player.State.ATTACK
	await _until(func() -> bool: return player.state == Player.State.MOVE)


func _check_modes() -> void:
	await _switch(true)
	var seen: Array = []
	for i in DamgaSwitch.MODES.size():
		await _mode(i)
		await _frames(2)
		var worn: Array = []
		for slot: Damga.Slot in [Damga.Slot.DASH, Damga.Slot.COMBO, Damga.Slot.HEAVY]:
			worn.append(slots.damga_in(slot) != null)
		seen.append(worn)
		_check("F5: %s" % DamgaSwitch.MODES[i], label.text.contains(DamgaSwitch.MODES[i]) and worn == [i in [0, 1], i in [0, 2], i in [0, 3]], [label.text, worn])


## Savuruşların yolu, zamanı ve hasarı Damgasızken ile kare kare aynı; iz Damga çıkınca eski rengine döner
func _check_same_swings() -> void:
	await _mode(0)
	var trail := (player.get_node(^"Effects") as PlayerEffects).trail
	for heavy: bool in [false, true]:
		var runs: Array[Array] = []
		var looks: Array[Array] = []
		for on: bool in [false, true, false]:
			await _switch(on)
			await _rest(OPEN_X)
			var log: Array = []
			var look: Array = []
			for i in 110:
				if i == 0 or (not heavy and i in [14, 30]):
					_press(&"attack")
				if i == 45 or (not heavy and i in [3, 17, 33]):
					_release(&"attack")
				await get_tree().physics_frame
				log.append([player.global_position, player.velocity, player.state, player.combat.phase, player.combat.move if player.combat.is_attacking() else -1, player.combat._index])
				look.append(trail.pixels())
			_release(&"attack")
			runs.append(log)
			looks.append(look)
		var struck := runs[0].filter(func(entry: Array) -> bool: return entry[3] == PlayerCombat.Phase.ACTIVE).size()
		_check("%s: yol, zaman ve asama Damgasizken ile ayni" % ("agir vurus" if heavy else "kombo"), runs[0] == runs[1] and struck > 8, struck)
		_check("  Damga cikinca kilic izi eskisiyle ayni", looks[0] == looks[2] and looks[0].any(func(cells: Dictionary) -> bool: return not cells.is_empty()))


func _check_combo_burn() -> void:
	await _switch(true)
	await _mode(2)
	await _rest(OPEN_X)
	_check("kindayken namlu yanmaz", _fire_stage()._blade.power == 0.0, _fire_stage()._blade.power)
	var burning := 0.0
	var fans := 0
	for i in 3:                      # boşa
		await _strike()
		burning = maxf(burning, _fire_stage()._blade.power)
		fans = _flames().filter(func(node: Node) -> bool: return node is FlameFan).size()
		_check("bosa %d. vurus: hilal%s" % [i + 1, ", yelpaze" if i == 2 else ""], _flames().any(func(node: Node) -> bool: return node is FlameCrescent) and fans == int(i == 2), _flames())
	_check("  cekiliyken namlu yanar", burning >= 1.0, burning)
	await _until(func() -> bool: return _flames().is_empty())
	await _rest(OPEN_X)
	await _dummy_kormos(26.0)
	var lit: Array = []
	for i in 3:
		await _strike()
		lit.append(_burn_of(kormos) != null)
	_check("yalniz 3. vurus tutusturur", lit == [false, false, true], lit)
	await _wait(2.5)
	_check("  tam kombo 4 + yanma 1: 6 canli Kormos olmez", kormos.hp == 1 and not kormos.dead, kormos.hp)
	kormos.free()
	await _rest(OPEN_X)
	await _dummy_kormos(26.0, 4)
	for i in 3:
		await _strike()
	await _wait(0.2)
	_check("  bu vurusla olen kor kor dagilir", kormos.dead and kormos.visual.ash_dissolve._material.shader == BurningBody.EMBER_ASH)
	await _wait(2.5)
	_check("  geride bir sey kalmaz", not is_instance_valid(kormos) and _flames().is_empty())
	# Domuz: tutuşur, demiri ateşten kırılmaz
	await _rest(OPEN_X)
	boar = _add("res://scenes/boar.tscn", player.global_position.x + 34.0) as Boar
	boar.set_physics_process(false)
	await _frames(3)
	for i in 3:
		await _strike()
	await _wait(1.5)
	_check("domuz komboda 1 yanar, demiri kirilmaz", boar.hp == 3 and not boar._iron_broken, boar.hp)
	boar.free()


func _check_heavy_wall() -> void:
	await _mode(3)
	await _rest(OPEN_X)
	await _dummy_kormos(26.0)
	await _only_heavy()
	await _wait(2.6)
	_check("tek agir vurus 3 + yanma 1: 6 canli Kormos olmez", kormos.hp == 2 and not kormos.dead, kormos.hp)
	kormos.free()
	await _rest(OPEN_X)
	await _dummy_kormos(26.0)
	await _heavy()                   # basılı tutuş: önden ilk vuruş da çıkar
	await _wait(2.6)
	_check("  yakindan tek basili tutus (1 + 3 + yanma 1) 1 can birakir", kormos.hp == 1 and not kormos.dead, kormos.hp)
	kormos.free()
	await _rest(OPEN_X)
	await _dummy_kormos(62.0)        # kılıcın erişmediği yerde
	await _only_heavy()
	var surge := _flames().filter(func(node: Node) -> bool: return node is FlameSurge)[0] as FlameSurge
	var foot := player.global_position.x
	var span := _hot_spans(surge)[0]
	_check("duvar one ~60 birim kosar", span.y - span.x > 54.0 and span.y - span.x < 66.0 and span.x > foot - 12.0 and span.z == FLOOR_Y, [foot, span])
	_check("  kilicin erismedigi dusmani tutusturur", _burn_of(kormos) != null and kormos.hp == 5, kormos.hp)
	Engine.time_scale = 0.0
	var age := surge._age
	await _frames(20)
	var frozen := surge._age - age
	Engine.time_scale = 1.0
	_check("  donmada durur", frozen < 0.02, frozen)
	var born: float = clock - surge._age
	await _until(func() -> bool: return not is_instance_valid(surge) or surge.hot_cells() == 0)
	_check("  ~1,2 sn yakar", clock - born > 0.95 and clock - born < 1.4, clock - born)
	await _wait(1.6)
	_check("  toplam 1 hasar", kormos.hp == 5, kormos.hp)
	kormos.free()
	# Hamlesi: balta kalkarken duvar değer
	var logs: Array[Array] = []
	for on: bool in [false, true]:
		await _switch(on)
		await _rest(OPEN_X)
		kormos = _add("res://scenes/kormos.tscn", OPEN_X + 58.0) as Kormos
		var log: Array = []
		var begin := clock
		kormos.state_changed.connect(func(s: Kormos.State) -> void: log.append([Kormos.State.keys()[s], snappedf(clock - begin, 0.001)]))
		player._iframe_timer = 9.0
		await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
		var far := kormos.global_position.x - player.global_position.x
		player.place_at(player.global_position - Vector2(maxf(60.0 - far, 0.0), 0.0))
		await _only_heavy()
		await _wait(0.5)
		logs.append(log.duplicate())
		if on:
			_check("duvar hamleyi kesmez", kormos.hp < 6 and logs[0] == logs[1] and log.size() >= 2, [kormos.hp, log])
		kormos.free()


func _check_wall_edges() -> void:
	await _switch(true)
	await _rest(1070.0)              # bloğun yüzü 1108
	await _only_heavy()
	var spans := _hot_spans(_trails()[0])
	_check("duvar blogun icine girmez", spans.size() == 1 and spans[0].y <= 1110.0 and spans[0].y > 1095.0, spans)
	await _rest(836.0, 136.0)        # basamak 864'te biter
	await _only_heavy()
	spans = _hot_spans(_trails()[0])
	_check("  kenarda durur, bosluga yurumez", spans.size() == 1 and spans[0].z == 136.0 and spans[0].y <= 867.0, spans)


## Yanma toplanmaz: güçlüsü zayıfın yerine geçer
func _check_burn_strength() -> void:
	var weak := load("res://data/damga/fire_combo_settings.tres") as FireSettings
	var middle := load("res://data/damga/fire_heavy_settings.tres") as FireSettings
	for case: Array in [["kombo", weak, 1], ["agir", middle, 1], ["dash", rules, 3], ["kombo, sonra dash", weak, 3, rules], ["kombo, sonra agir", weak, 1, middle], ["agir, sonra dash", middle, 3, rules], ["dash, sonra kombo", rules, 3, weak]]:
		await _rest(OPEN_X)
		await _dummy_kormos(120.0, 20)
		EnemyBurn.ignite(kormos, case[1])
		await _wait(0.4)
		var took := true
		if case.size() > 3:
			took = EnemyBurn.ignite(kormos, case[3])
		await _until(func() -> bool: return _burn_of(kormos) == null)
		_check("yanma (%s): %d" % [case[0], case[2]], 20 - kormos.hp == case[2] and took == (case[0] not in ["dash, sonra kombo", "kombo, sonra agir"]), 20 - kormos.hp)
		kormos.free()


## Üç Damga birden: sıcak hava ve kenar ışığı tek
func _check_shared_fire_stage() -> void:
	await _mode(0)
	await _rest(OPEN_X)
	await _dummy_kormos(60.0, 40)
	await _dash()
	await _hold(&"move_left", 0.03)
	for i in 3:
		await _strike()
	await _only_heavy()
	var hazes := _extras().filter(func(node: Node) -> bool: return node is HeatHaze).size()
	var rims: Dictionary[Node, int] = {}
	for node: Node in _extras():
		if node is RimLight:
			rims[node.get_parent()] = rims.get(node.get_parent(), 0) + 1
	_check("uc ates birden: sicak hava ve kenar isigi tek", hazes == 1 and rims.size() >= 2 and rims.values().max() == 1, [hazes, rims.values()])
	kormos.free()


func _check_sword_clear() -> void:
	await _rest(OPEN_X)
	await _only_heavy()
	for i in 3:
		await _strike()
	await _until(func() -> bool: return player.state == Player.State.MOVE)
	await _frames(3)                 # kılıç kına girsin: çekili namlu yeni odada da yanar
	Events.room_entered.emit("deneme", "")
	await _frames(2)
	_check("oda degisince kilicin atesi toplanir", _flames().is_empty() and _extras().is_empty(), _flames())
	await _only_heavy()
	for i in 3:
		await _strike()
	await _switch(false)
	await _wait(1.2)
	_check("kapatinca kilicin atesi ve ortak sahne toplanir", _flames().is_empty() and _extras().is_empty() and slots.get_child_count() == 2, [_flames(), slots.get_children()])
	await _mode(1)


# ---------------- Ölçülmüş veriler ----------------

## Yeni koşuda kabzayı elin örttüğü kareler: orada işaret elin üstünde durur, yeri komşu karelerin arasıdır
const COVERED: Dictionary[StringName, Array] = {&"run_v2": [13, 14, 27], &"run_v3": [10]}

## İşaret, kılıcın göründüğü her karede kılıcın kendi pikselinin üstünde
func _check_mark() -> void:
	var pose := (slots.get_node("SwordMark") as SwordMark).pose
	_check("kosunun kabza yeri olculmus, her karesi", pose.hilt.get(player.visual.run_clip(), PackedVector2Array()).size() == player.visual._clips[player.visual.run_clip()].frame_count() * 2)
	for layer: StringName in [&"blade", &"sword"]:
		var poses := pose.blade if layer == &"blade" else pose.hilt
		var total := 0
		var near := 0
		for clip_name: StringName in poses:
			for cell: int in poses[clip_name].size() / 2:
				var ends := poses[clip_name].slice(cell * 2, cell * 2 + 2)
				if ends[0] == ends[1]:
					continue
				total += 1
				var is_covered: bool = layer == &"sword" and cell in COVERED.get(clip_name, [])
				var sheet := player.visual._skins[&"arm" if is_covered else layer].sheet_for(clip_name)
				var image := sheet.texture.get_image()
				var at := ends[0].lerp(ends[1], SwordMark.ALONG if layer == &"blade" else 0.0) - Vector2(sheet.cell.position)
				var region := sheet.region(cell)
				var touches := false
				for y in range(-4, 5):
					for x in range(-4, 5):
						var pixel := Vector2i(at) + Vector2i(x, y)
						if Rect2i(Vector2i.ZERO, Vector2i(region.size)).has_point(pixel):
							touches = touches or image.get_pixelv(Vector2i(region.position) + pixel).a > 0.5
				near += int(touches)
		_check("isaret her karede %s ustunde" % ("namlunun" if layer == &"blade" else "kabzanin"), total > 40 and near == total, [near, total])


func _check_spots() -> void:
	for path: String in ["res://scenes/kormos.tscn", "res://scenes/boar.tscn"]:
		var enemy := (load(path) as PackedScene).instantiate() as Enemy
		var known := 0
		var bodies := 0
		for node: Node in enemy.find_children("Body", "Sprite2D", true, false):
			var sprite := node as Sprite2D
			bodies += 1
			known += int(rules.body_spots.knows(sprite) and rules.body_spots.sheets[sprite.texture.resource_path].size() % (sprite.hframes * sprite.vframes) == 0)
		_check("alev yerleri butun karelere olculmus: %s" % enemy.name, bodies > 0 and known == bodies, [known, bodies])
		enemy.free()


func _check_main_game() -> void:
	var found := Array(ResourceLoader.get_dependencies("res://scenes/game.tscn")).filter(func(path: String) -> bool: return path.contains("trial"))
	_check("ana oyunda deneme parcasi (F4) yok", found.is_empty(), found)
	var worn := Array(ResourceLoader.get_dependencies("res://scenes/game.tscn")).filter(func(path: String) -> bool: return path.contains("fire_heavy"))
	_check("  agir vurusun ates duvari ana oyunda takili degil", worn.is_empty(), worn)


# ---------------- Kare kare özet ----------------

## Tohumlu, robotla aynı girdi: ateşin çizdiği ve yaktığı her şey, kare kare
func _record_fire() -> Array:
	await _rest(OPEN_X)
	KormosVisual._born = 0           # soluması hep aynı yerden başlasın
	kormos = _add("res://scenes/kormos.tscn", OPEN_X + 40.0) as Kormos
	kormos.set_physics_process(false)
	await _frames(3)
	seed(7)
	WindEmbers.dice.seed = 7
	await _dash()
	await _hold(&"move_left", 0.05)
	var log: Array = []
	for i in 170:
		await get_tree().physics_frame
		var shown: Array = [kormos.hp]
		for trail: FireTrail in _trails():
			for y: float in trail._rows:
				var row := trail._rows[y]
				shown.append([y, row.born.duplicate(), row.back.powers.duplicate(), row.front.powers.duplicate(), row.glow.powers.duplicate(), row.back.lean, trail.hot_cells()])
		var burn := _burn_of(kormos)
		if burn:
			shown.append([burn.power, burn.points.duplicate(), burn._wall.powers.duplicate(), burn._wall.position])
		log.append(shown)
	kormos.free()
	await _until(func() -> bool: return _trails().is_empty())
	return log


# ---------------- Ölçüm ----------------

## Yalnız dash'le ve yalnız komboyla Körmös'ü öldürme süresi (duran hedef)
func _measure_dash_only() -> void:
	await _switch(true)
	for count: int in [3, 2]:
		rules.hit_count = count
		await _rest(OPEN_X)
		kormos = _add("res://scenes/kormos.tscn", OPEN_X + 34.0) as Kormos
		kormos.set_physics_process(false)
		kormos.respawns = false
		var begin := clock
		var side := &"move_right"
		while is_instance_valid(kormos) and not kormos.dead:
			if player.state == Player.State.MOVE and player.dash._cooldown_timer <= 0.0:
				await _dash(side)
				side = &"move_left" if side == &"move_right" else &"move_right"
			await _frames(1)
		print("yalniz dash, %d vuruslu yanma: %.2f sn" % [count, clock - begin])
		await _wait(1.0)
	await _switch(false)
	await _rest(OPEN_X)
	kormos = _add("res://scenes/kormos.tscn", OPEN_X + 26.0) as Kormos
	kormos.set_physics_process(false)
	kormos.respawns = false
	var start := clock
	while is_instance_valid(kormos) and not kormos.dead:
		await _strike()
	print("yalniz kombo: %.2f sn" % (clock - start))
	# Kılıçtaki ateşle: tek kombo, basılı tutulan ağır vuruş (önden ilk vuruş çıkar) ve ikisi art arda
	await _wait(2.0)
	for fire: bool in [false, true]:
		await _switch(fire)
		await _mode(0)
		for case: String in ["tek kombo", "basili agir vurus", "kombo kombo"]:
			await _rest(OPEN_X)
			await _dummy_kormos(26.0)
			var begin := clock
			if case == "basili agir vurus":
				await _heavy()
			else:
				for i in 3 if case == "tek kombo" else 6:
					await _strike()
			await _until(func() -> bool: return not is_instance_valid(kormos) or kormos.dead or clock - begin > 3.0)
			print("%s, ates %s: can %s, %.2f sn" % [case, "acik" if fire else "kapali", "oldu" if not is_instance_valid(kormos) or kormos.dead else str(kormos.hp), clock - begin])
			await _wait(2.6)
			if is_instance_valid(kormos):
				kormos.free()
