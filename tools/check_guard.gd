extends "res://tools/check_feel.gd"
## Savunan Körmös (deneme, 0 tuşu; GuardRules, KormosGuard, GuardLook, GuardSounds, GuardTrial). Pencere açmaz.
## godot --headless --fixed-fps 60 --path . res://tools/check_guard.tscn   (APPDATA yolunda kut_demo olmalı)

const RULES := "res://data/enemies/kormos_guard.tres"
const KORMOS := preload("res://scenes/kormos.tscn")
const LAST_ROOM := 2
const HP := 60
const PLAIN_HP := 42

var rules: GuardRules
var bounces: Array[HitData] = []
var breaks: Array[float] = []


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	rules = world.tweaks.rules.guard
	_guard_data()
	await _guard_key()
	world.tweaks.guards.is_on = true
	await _guard_stance()
	await _guard_turns()
	await _guard_iron()
	await _guard_combo()
	await _guard_player()
	await _guard_look()
	world.tweaks.guards.is_on = false
	_finish()


# ---------------- Yardımcılar ----------------

## Düz odada, oyuncunun gap kadar sağında savunan; kendiliğinden balta kaldırmaz
func _guarded(gap: float) -> Kormos:
	_let_go()
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await _flat_room()
	for enemy: Enemy in _living():
		enemy.free()
	player.health.fill()
	player._iframe_timer = 0.0
	player.combat.drop_order()
	player.place_at(Vector2(400.0, FLOOR))
	player.facing = 1.0
	var kormos := _make(true)
	kormos.position = Vector2(400.0 + gap, FLOOR)
	world.fight._admit(kormos)
	kormos._cooldown = 9.0
	bounces.clear()
	breaks.clear()
	kormos.guard.bounced.connect(func(hit: HitData) -> void: bounces.append(hit))
	kormos.guard.iron_broke.connect(func(direction: float) -> void: breaks.append(direction))
	return kormos


func _make(guards: bool) -> Kormos:
	var kormos := KORMOS.instantiate() as Kormos
	kormos.stats = world.fight._tempo.tuned(kormos.stats)
	world.fight._power.prepare(kormos)
	kormos.attack_gate = world.fight._may_attack
	if guards:
		GuardTrial.arm(kormos, rules)
	return kormos


## Duruşu kurulana dek bekler
func _braced(gap: float) -> Kormos:
	var kormos := await _guarded(gap)
	await _until(kormos.guard.is_guarding, 30)
	return kormos


## Duruşta değil, yeniden duruş alabilir, az önce vurulmuş: komboyu yiyor
func _fresh(gap: float) -> Kormos:
	var kormos := await _braced(gap)
	kormos.guard._drop_stance()
	kormos.guard._spent = false
	return kormos


func _blow(kormos: Kormos, direction: float = 1.0, push: float = COMBO_PUSH, crushing: bool = false) -> HitData:
	var hit := HitData.create(3 if crushing else 1, direction, push, player.global_position.x)
	hit.crushing = crushing
	kormos.take_hit(hit)
	return hit


## Bu kadar vuruş puanından sonra kalan can (FightPower: her puan damage_scale kadar)
func _left(kormos: Kormos, points: Array[int]) -> int:
	var hp := kormos.max_hp
	for point: int in points:
		hp -= roundi(point * kormos.damage_scale)
	return hp


func _look(kormos: Kormos) -> GuardLook:
	return kormos.get_children().filter(func(node: Node) -> bool: return node is GuardLook)[0] as GuardLook


func _sounds(kormos: Kormos) -> GuardSounds:
	return kormos.get_children().filter(func(node: Node) -> bool: return node is GuardSounds)[0] as GuardSounds


func _press_zero(label: GuardSwitch) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_0
	key.pressed = true
	label._unhandled_key_input(key)


## Dalgadaki savunanlar
func _armed(group: Array[Enemy]) -> int:
	return group.filter(func(enemy: Enemy) -> bool: return is_instance_valid(enemy) and enemy is Kormos and (enemy as Kormos).guard != null).size()


# ---------------- Veri ----------------

func _guard_data() -> void:
	var fresh := ResourceLoader.load(RULES, "", ResourceLoader.CACHE_MODE_IGNORE) as GuardRules
	_check("veri: dosyada kapali; yalniz 0 tusu acar", fresh != null and not fresh.is_on and not rules.is_on and not world.tweaks.guards.is_on)
	_check("  bozkirin kurallari ayni dosyayi kullanir", rules == load(RULES))
	_check("  can 42 -> 60, omuz demiri 1", roundi(PLAIN_HP * rules.hp_share) == HP and rules.irons == 1, roundi(PLAIN_HP * rules.hp_share))
	_check("  durus: 0,10 sn'de kurulur, 1,2 sn surer, 110 birimden yakin, 0,4 sn'dir vurulmamis", rules.form_time == 0.1 and rules.stance_time == 1.2 and rules.near == 110.0 and rules.quiet_time == 0.4)
	_check("  sekme: yeni vurus 0,12 sn bekler, karsilik 0,5 sn, tus basiliysa 0,65 sn", rules.wait == 0.12 and rules.answer_time == 0.5 and rules.held_answer_time == 0.65)
	_check("  demir kirilinca 1,9 sn acik; boy yuzde 10 buyuk", rules.open_time == 1.9 and rules.open_feel != null and is_equal_approx(rules.size, 1.1))
	_check("  sesler eldekiler: direnc 3, catlama 3", rules.bounce_sounds.size() == 3 and rules.break_sounds.size() == 3 and rules.bounce_sounds.all(func(one: AudioStream) -> bool: return one.resource_path.contains("darbe_kormos_direnc")) and rules.break_sounds.all(func(one: AudioStream) -> bool: return one.resource_path.contains("domuz_yuz_catlama")) and rules.bounce_pitch < 1.0)
	var marked := 0
	for room: String in world.fights:
		for wave: FightWave in world.fights[room].waves:
			marked += wave.guards
	var last := (load("res://data/trial/steppe_fight_3.tres") as RoomFightPlan).waves[-1]
	_check("  yalniz 3. odanin son dalgasi isaretli: uc Kormos'un ilki", marked == 1 and last.guards == 1 and last.enemies.size() == 3, marked)


# ---------------- Tuş ve dalga ----------------

func _call_last() -> Array[Enemy]:
	await _open_room(LAST_ROOM)
	var wave := world.fight._waiting[-1]
	var made: Array[Enemy] = []
	world.fight.made.connect(func(_wave: FightWave, group: Array[Enemy]) -> void: made.assign(group))
	world.fight._waiting.erase(wave)
	world.fight._call_wave(wave)
	await _frames(3)
	return made


func _guard_key() -> void:
	var below := world.get_node(^"HUDLayer/TrialSwitch") as TrialSwitch
	var label := below.get_node_or_null(^"GuardSwitch") as GuardSwitch
	_check("tus: acilista kapali, sol altta kendi satirinda yazar", label != null and label.text == "Savunan Körmös: kapalı  [0]" and label.is_visible_in_tree() and label.global_position.y < below.global_position.y, label.text if label else "yok")
	_check("  tempo yazisi oldugu gibi; yazi onun cocugu: menuden acilan oyunda birlikte silinir", below.text == "Tempo: Hızlı  [F8 / T]" and label.get_parent() == below, below.text)
	var group := await _call_last()
	_check("  kapaliyken son dalgada savunan yok", group.size() == 3 and _armed(group) == 0, group.size())
	_press_zero(label)
	_check("  0: acilir, yazi degisir; veri dosyasi degismez", world.tweaks.guards.is_on and not rules.is_on and label.text == "Savunan Körmös: açık  [0]", label.text)
	await _frames(3)
	_check("    sahadaki dusman degismez", _armed(group) == 0 and group.all(func(enemy: Enemy) -> bool: return is_instance_valid(enemy)))
	group = await _call_last()
	var first := group[0] as Kormos
	_check("  acikken son dalganin ilk Kormos'u savunan, tek", _armed(group) == 1 and first.guard != null, _armed(group))
	_check("    cani 60, otekilerin 42", first.max_hp == HP and group.slice(1).all(func(enemy: Enemy) -> bool: return enemy.max_hp == PLAIN_HP), first.max_hp)
	_check("    gorunusu ve sesi takili", _look(first) != null and _sounds(first) != null)
	_press_zero(label)
	_check("  0 yeniden: kapanir; sahadaki savunan kalir", not world.tweaks.guards.is_on and label.text.contains("kapalı") and first.guard != null and _armed(group) == 1)
	var font := label.get_theme_font(&"font")
	_check("  yazi ekrandan tasmaz", Array(label.text.split("\n")).all(func(line: String) -> bool: return label.global_position.x + font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size(&"font_size")).x <= world.get_viewport().get_visible_rect().size.x), label.text)


# ---------------- Duruş ----------------

func _guard_stance() -> void:
	var kormos := await _guarded(150.0)
	await _frames(12)
	_check("durus: 110 birimden uzakta almaz, yurur", not kormos.guard.in_stance() and kormos.state == Kormos.State.WALK, Kormos.State.keys()[kormos.state])
	await _until(kormos.guard.in_stance, 150)
	var gap := kormos.global_position.x - player.global_position.x
	_check("  110 birime girince alir", kormos.guard.in_stance() and gap < rules.near and gap > rules.near - 4.0, gap)

	kormos = await _guarded(60.0)
	await _until(kormos.guard.in_stance, 20)
	var began := Engine.get_physics_frames()
	_check("  yakinda hemen alir: durur, oyuncuya bakar", kormos.guard.in_stance() and kormos.state == Kormos.State.IDLE and kormos.facing == -1.0)
	_check("    kurulurken geri cevirmez", not kormos.guard.is_guarding())
	await _until(kormos.guard.is_guarding, 12)
	_check("    0,10 sn'de kurulur", absi(Engine.get_physics_frames() - began - roundi(rules.form_time * 60.0)) <= 1, Engine.get_physics_frames() - began)
	await _frames(2)
	var pose := kormos.visual.guard_figure
	var shown := kormos.visual.figure.get_children().filter(func(one: Node) -> bool: return (one as Node2D).visible)
	_check("    kendi pozu gorunur, yalniz o: alti katman, omuz demiri ayri", _look(kormos).is_posed() and shown == [pose] and pose.get_child_count() == 6 and pose.get_node_or_null(^"Iron") is Sprite2D, shown)
	_check("    yanarsa alevler pozda da govdeye oturur", (load("res://data/damga/burn_spots.tres") as BurnSpots).knows(pose.get_node(^"Body") as Sprite2D))
	_check("    arkadasi vurulunca atilmaz", not kormos.can_rush())
	var place := kormos.global_position.x
	player.place_at(Vector2(place + 40.0, FLOOR))
	await _frames(12)
	_check("    yerinden oynamaz, arkasina gecene donmez", absf(kormos.global_position.x - place) < 0.5 and kormos.facing == -1.0 and kormos.state == Kormos.State.IDLE, kormos.facing)
	player.place_at(Vector2(place - 60.0, FLOOR))
	await _until(func() -> bool: return not kormos.guard.in_stance(), 120)
	var lasted := Engine.get_physics_frames() - began
	_check("  vurus gelmezse %.1f sn sonra biter" % (rules.form_time + rules.stance_time), absi(lasted - roundi((rules.form_time + rules.stance_time) * 60.0)) <= 2, lasted)
	_check("    beklemeden hamleye gecer", kormos._cooldown <= 0.0, kormos._cooldown)
	kormos._cooldown = 9.0
	await _frames(40)
	_check("    baltasini indirmeden yeniden durus almaz", not kormos.guard.in_stance() and kormos.guard.has_iron())
	kormos._enter(Kormos.State.STUCK)
	await _until(kormos.guard.in_stance, 90)
	_check("    baltasi indikten sonra yeniden alir", kormos.guard.in_stance())
	kormos.shaken(1.0, 10.0, 0.2)
	_check("  sarsilinca durus bozulur", not kormos.guard.in_stance() and kormos.state == Kormos.State.STAGGER)

	kormos = await _braced(40.0)
	var friend := _make(false)
	friend.position = kormos.position
	world.fight._admit(friend)
	friend._cooldown = 9.0
	place = kormos.global_position.x
	await _frames(14)
	_check("  durustayken ic ice giren arkadasi kayar, kendisi kaymaz", absf(kormos.global_position.x - place) < 0.5 and absf(friend.global_position.x - place) > 10.0, [kormos.global_position.x - place, friend.global_position.x - place])


# ---------------- Geri çevirme ----------------

func _guard_turns() -> void:
	var kormos := await _braced(40.0)
	var hit := _blow(kormos)
	_check("sekme: onden gelen vurus islemez, can gitmez", kormos.hp == HP and hit.turned == rules and bounces.size() == 1 and kormos.guard.bounces == 1, kormos.hp)
	_check("  itilmez, durus biter", kormos.velocity.x == 0.0 and not kormos.guard.in_stance())
	_check("  karsilik baltasi kalkar: %.1f sn'de iner, parlar" % rules.answer_time, kormos.state == Kormos.State.RAISE and kormos.is_answering and absf(kormos.hit_in() - rules.answer_time) < 0.02 and kormos.guard.is_countering, kormos.hit_in())
	var landed := await _wait_strike(kormos)
	_check("    %.1f sn sonra iner (sekmenin duraksamasi ayri)" % rules.answer_time, absi(landed - roundi((rules.answer_time + rules.hitstop) * 60.0)) <= 2, landed)
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK, 20)
	_check("    balta inince karsilik biter", not kormos.guard.is_countering)

	kormos = await _guarded(40.0)
	await _until(kormos.guard.in_stance, 20)
	hit = _blow(kormos)
	_check("  kurulurken vurulursa: islemis, durus bozulmus, demir yerinde", kormos.hp == _left(kormos, [1]) and hit.turned == null and not kormos.guard.in_stance() and kormos.guard.irons == 1 and bounces.is_empty(), kormos.hp)

	kormos = await _braced(40.0)
	hit = _blow(kormos, -1.0)
	_check("  arkadan vurus: hasar tam, durus bozulur, demir kalir", kormos.hp == _left(kormos, [1]) and hit.turned == null and not kormos.guard.in_stance() and kormos.guard.irons == 1, kormos.hp)

	kormos = await _braced(40.0)
	world.tweaks.queue._queue.max_attackers = 0
	_blow(kormos)
	_check("  saldiri sirasi doluysa karsilik bekler: borclanir", kormos.state == Kormos.State.IDLE and kormos._debt > 0.0 and kormos.guard.is_countering, Kormos.State.keys()[kormos.state])
	world.tweaks.queue._queue.max_attackers = 3

	var plain := _make(false)
	plain.position = Vector2(520.0, FLOOR)
	world.fight._admit(plain)
	await _frames(3)
	hit = _blow(plain)
	_check("  siradan Kormos: savunma yok, vurus isler", plain.guard == null and plain.hp == _left(plain, [1]) and hit.turned == null and plain.get_children().all(func(node: Node) -> bool: return not node is GuardLook), plain.hp)


func _wait_strike(kormos: Kormos) -> int:
	var frames := 0
	while frames < 120 and kormos.state != Kormos.State.STRIKE:
		await _frames(1)
		frames += 1
	return frames


# ---------------- Omuz demiri ----------------

func _guard_iron() -> void:
	for how: String in ["durusta onden", "durus kurulurken", "durusta arkadan", "durus yokken"]:
		var kormos: Kormos
		if how == "durus kurulurken":
			kormos = await _guarded(40.0)
			await _until(kormos.guard.in_stance, 20)
		else:
			kormos = await _braced(40.0)
		if how == "durus yokken":
			kormos.guard._drop_stance()
		var hit := _blow(kormos, -1.0 if how == "durusta arkadan" else 1.0, 240.0, true)
		_check("demir: agir vurus %s kirar" % how, kormos.guard.irons == 0 and breaks.size() == 1 and hit.turned == null and kormos.hp == _left(kormos, [3]), [kormos.guard.irons, kormos.hp])
		if how != "durusta onden":
			continue
		_check("  %.1f sn acik kalir" % rules.open_time, kormos.state == Kormos.State.STAGGER and absf(kormos.open_left() - rules.open_time) < 0.02 and kormos.is_open(), kormos.open_left())
		await _frames(30)
		var left := kormos.open_left()
		_blow(kormos, 1.0, THIRD_PUSH)
		_check("    acikken yedigi vurus sureyi kisaltmaz", kormos.state == Kormos.State.STAGGER and absf(kormos.open_left() - left) < 0.02 and kormos.hp == _left(kormos, [3, 1]), kormos.open_left())
		await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER, 120)
		kormos._cooldown = 9.0
		await _frames(50)
		_check("    demiri kirilan bir daha durus almaz", not kormos.guard.in_stance() and kormos.state <= Kormos.State.WALK)
		var hp := kormos.hp
		_blow(kormos)
		_check("    vurus artik hep isler", kormos.hp == hp - 10 and bounces.is_empty())

	var kormos := await _braced(40.0)
	_blow(kormos)
	kormos.parried(player, player.parry.feel_for(kormos))
	_check("  Q, sekmenin karsilik baltasini karsilayinca kirar: %.1f sn acik" % rules.open_time, kormos.guard.irons == 0 and breaks.size() == 1 and kormos.state == Kormos.State.STAGGER and absf(kormos.open_left() - rules.open_time) < 0.02, kormos.open_left())

	kormos = await _braced(40.0)
	kormos.guard._drop_stance()
	kormos._enter(Kormos.State.RAISE)
	kormos.parried(player, player.parry.feel_for(kormos))
	_check("  Q, siradan baltasinda kirmaz: olagan acik (%.1f sn)" % kormos.parry_stagger, kormos.guard.irons == 1 and breaks.is_empty() and absf(kormos.open_left() - kormos.parry_stagger) < 0.02, kormos.open_left())


# ---------------- Kombo ----------------

func _guard_combo() -> void:
	var kormos := await _fresh(40.0)
	_blow(kormos)
	await _frames(10)
	_check("kombo: ilk vurus isler; durus almaz, karsilik baltasi kaldirmaz", kormos.hp == _left(kormos, [1]) and not kormos.guard.in_stance() and kormos.state == Kormos.State.IDLE, Kormos.State.keys()[kormos.state])
	_blow(kormos)
	await _frames(10)
	_check("  ikinci vurus da", kormos.hp == _left(kormos, [1, 1]) and not kormos.guard.in_stance() and kormos.state == Kormos.State.IDLE)
	var hit := HitData.create(2, 1.0, THIRD_PUSH, player.global_position.x)
	kormos.take_hit(hit)
	_check("  son vurus isler ve iter, ama sersemletmez: durusunu kurar", kormos.hp == _left(kormos, [1, 1, 2]) and kormos.velocity.x > 0.0 and kormos.state == Kormos.State.IDLE and kormos.guard.in_stance() and kormos._debt <= 0.0, [kormos.hp, Kormos.State.keys()[kormos.state]])
	await _until(kormos.guard.is_guarding, 12)
	_blow(kormos)
	_check("  ardindan gelen vurus seker", kormos.hp == _left(kormos, [1, 1, 2]) and bounces.size() == 1)

	kormos = await _fresh(40.0)
	_blow(kormos)
	var waited := 0
	while waited < 60 and not kormos.guard.in_stance():
		await _frames(1)
		waited += 1
	_check("  kombo yarida kalirsa %.1f sn sonra durus alir" % rules.quiet_time, absi(waited - roundi(rules.quiet_time * 60.0)) <= 2, waited)

	kormos = await _braced(40.0)
	kormos.guard._drop_stance()
	_blow(kormos, 1.0, THIRD_PUSH)
	_check("  durusunu harcamissa son vurus sersemletir", kormos.state == Kormos.State.STAGGER and not kormos.guard.in_stance())

	kormos = await _fresh(40.0)
	_blow(kormos, -1.0, THIRD_PUSH)
	_check("  arkadan gelen son vurus sersemletir", kormos.state == Kormos.State.STAGGER and not kormos.guard.in_stance())

	kormos = await _fresh(40.0)
	kormos._enter(Kormos.State.STUCK)
	_blow(kormos, 1.0, THIRD_PUSH)
	_check("  baltasi sapliyken gelen son vurus sersemletir", kormos.state == Kormos.State.STAGGER and not kormos.guard.in_stance())


# ---------------- Oyuncu ----------------

func _swing_into(kormos: Kormos, holds: bool) -> Array[int]:
	var count: Array[int] = [0, 0]
	var on_land := func(_step: AttackStep) -> void: count[0] += 1
	var on_turn := func(_hit: HitData) -> void: count[1] += 1
	player.combat.hit_landed.connect(on_land)
	player.combat.hit_turned.connect(on_turn)
	Input.action_press(&"attack")
	await _frames(1)
	if not holds:
		Input.action_release(&"attack")
	await _until(func() -> bool: return count[1] > 0 or count[0] > 0, 30)
	player.combat.hit_landed.disconnect(on_land)
	player.combat.hit_turned.disconnect(on_turn)
	return count


func _guard_player() -> void:
	var kormos := await _braced(28.0)
	var count := await _swing_into(kormos, false)
	_check("oyuncu: vurusu seker; isabet sayilmaz", count == [0, 1] and kormos.hp == HP and bounces.size() == 1, count)
	_check("  can gitmez, sersemlemez, vurus kesilir", player.health.is_full() and player.state == Player.State.MOVE and not player.combat.is_attacking(), Player.State.keys()[player.state])
	_check("  kombo sirasi silinmez", player.combat._index == 1 and player.combat._grace_timer > 0.0, player.combat._index)
	_check("  karsilik %.1f sn'de (tus birakilmis)" % rules.answer_time, absf(kormos.hit_in() - rules.answer_time) < 0.05, kormos.hit_in())
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await get_tree().process_frame
	_check("  resmi birkac kare geri oynar", player.visual.clip.clip_name == &"attack_1" and player.visual.frame < PlayerAnimator.HIT_FRAMES[0], [player.visual.clip.clip_name, player.visual.frame])
	Input.action_press(&"attack")
	var waited := 0
	while waited < 30 and player.state != Player.State.ATTACK:
		await _frames(1)
		waited += 1
		Input.action_release(&"attack")
		if waited % 2 == 0:
			Input.action_press(&"attack")
	_check("  yeni vurus %.2f sn bekler, sonra siradaki cikar" % rules.wait, waited >= roundi(rules.wait * 60.0) - 1 and waited <= roundi(rules.wait * 60.0) + 3 and player.combat._index == 1, waited)

	kormos = await _braced(28.0)
	await _swing_into(kormos, false)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	Input.action_press(&"dash")
	await _frames(2)
	_check("  dash hemen cikar", player.state == Player.State.DASH, Player.State.keys()[player.state])
	_let_go()

	kormos = await _braced(28.0)
	await _swing_into(kormos, false)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	Input.action_press(&"parry")
	await _frames(2)
	_check("  Q hemen cikar", player.parry.is_open())
	_let_go()

	kormos = await _braced(28.0)
	Input.action_press(&"jump")
	await _frames(2)
	Input.action_release(&"jump")
	await _frames(4)
	var in_air := not player.is_on_floor()
	count = await _swing_into(kormos, false)
	_check("  havadan vurus da seker: can gitmez, sersemlemez", in_air and count == [0, 1] and kormos.hp == HP and player.health.is_full() and player.state != Player.State.HURT, [in_air, count, Player.State.keys()[player.state]])
	_let_go()
	await _until(func() -> bool: return player.is_on_floor() and Engine.time_scale == 1.0, 90)

	kormos = await _braced(28.0)
	count = await _swing_into(kormos, true)
	_check("  tus basiliyken seken vurus: karsilik %.2f sn'de" % rules.held_answer_time, count == [0, 1] and absf(kormos.hit_in() - rules.held_answer_time) < 0.05, kormos.hit_in())
	var margin := INF
	for i in 80:
		if kormos.guard.irons == 0 or player.state == Player.State.HURT:
			break
		margin = kormos.hit_in()
		await _frames(1)
	_let_go()
	_check("    tusu birakmayanin agir vurusu baltadan once gelir, demiri kirar", kormos.guard.irons == 0 and player.health.is_full() and margin >= 0.08 and margin < 1.0, "pay %.2f sn" % margin)
	print("AGIR PAY %.3f" % margin)

	kormos = await _braced(28.0)
	await _swing_into(kormos, false)
	await _until(func() -> bool: return kormos.hit_in() <= 0.12, 60)
	Input.action_press(&"parry")
	await _until(func() -> bool: return kormos.guard.irons == 0 or player.state == Player.State.HURT, 40)
	_let_go()
	_check("  karsilik baltasini Q ile karsilayan demiri kirar", kormos.guard.irons == 0 and player.health.is_full() and kormos.state == Kormos.State.STAGGER, [kormos.guard.irons, Kormos.State.keys()[kormos.state]])
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)


# ---------------- Görünüş ve ses ----------------

func _guard_look() -> void:
	var kormos := await _braced(40.0)
	var plain := _make(false)
	plain.position = Vector2(560.0, FLOOR)
	world.fight._admit(plain)
	var material := kormos.visual.body_material()
	_check("gorunus: resmi yuzde 10 buyuk, kutulari ayni", is_equal_approx(kormos.visual.figure.scale.y, plain.visual.figure.scale.y * rules.size) and kormos.scale == Vector2.ONE and (kormos.get_node(^"CollisionShape2D") as CollisionShape2D).shape == (plain.get_node(^"CollisionShape2D") as CollisionShape2D).shape and (kormos.hurtbox.get_child(0) as CollisionShape2D).shape == (plain.hurtbox.get_child(0) as CollisionShape2D).shape, kormos.visual.figure.scale)
	var look := _look(kormos)
	await _frames(2)
	_check("  durusta omuz demirinin kendi katmani kizgin (isi 0,65); govdedeki omuz boyasi o sirada kapali", look.is_posed() and look.plate().visible and is_equal_approx(look.plate().material.get_shader_parameter(&"heat"), rules.plate_heat) and material.get_shader_parameter(&"iron_heat") == 0.0, look.plate().material.get_shader_parameter(&"heat"))
	_check("  siradan Kormos'ta ne poz ne kizgin demir", material.shader == rules.iron_shader and plain.visual.body_material().shader != rules.iron_shader and plain.visual.guard_figure == null)
	var tone := rules.iron_color
	_check("    turuncu, turkuaz degil", tone.r > 0.8 and tone.g > 0.3 and tone.g < 0.7 and tone.b < 0.3, tone)
	var sounds := _sounds(kormos)
	var heard_bounce: Array[int] = []
	var heard_break: Array[int] = []
	sounds._bounce.played.connect(func(variant: int, _pitch: float, _db: float) -> void: heard_bounce.append(variant))
	sounds._break.played.connect(func(variant: int, _pitch: float, _db: float) -> void: heard_break.append(variant))
	_blow(kormos)
	_check("  sekmede kucuk kivilcim ve kalin direnc sesi", look._sparks.is_playing() and heard_bounce.size() == 1 and heard_break.is_empty() and sounds._bounce._voices.any(func(voice: AudioStreamPlayer) -> bool: return voice.stream != null and voice.pitch_scale < 0.9), heard_bounce)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await _frames(2)
	_check("    durus resmi biter; oteki resimlerde omuz boyasi kizgin", not look.is_posed() and material.get_shader_parameter(&"iron_heat") == 1.0, material.get_shader_parameter(&"iron_heat"))
	kormos.parried(player, player.parry.feel_for(kormos))
	_check("  demir kirilinca parcalar omuzdan sacilir, catlama sesi", look._shards._shards.size() > 0 and heard_break.size() == 1 and look.shoulder().y < kormos.global_position.y - 20.0, look._shards._shards.size())
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	await _frames(roundi(rules.cool_time * 60.0) + 6)
	_check("    kizginlik soner", material.get_shader_parameter(&"iron_heat") == 0.0, material.get_shader_parameter(&"iron_heat"))
