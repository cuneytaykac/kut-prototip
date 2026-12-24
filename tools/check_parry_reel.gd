extends "res://tools/check_parry.gd"
## Körmös'ün yeni parry tepkisi (KormosVisual.parry_reel), pencere açmaz: kare sırası ve süreleri, vuruşta baştan başlamama,
## kısa sersemlik, çökükken ölüm, kapalıyken eski tepki. Çalıştırma koşulu check_kormos.gd ile aynı.
## godot --headless --fixed-fps 60 --path . res://tools/check_parry_reel.tscn [-- sigar]   (sigar: yalnız ölçüm)

const LIGHT := 80.0
const HEAVY := 190.0
const DAZE := 10             ## Sayfada: 0-9 savrulma ve tutunma, 10-19 döngü, 20-21 irkilme, 22-25 toparlanma
const GROUNDED := 8          ## Baltanın yere değdiği ilk kare (t5)
const RAISED := 24           ## Baltanın yerden kalktığı ilk kare (r2); r1'de ağız hâlâ zemin çizgisinde

const STAGGER := 0.8
const GROUND := 0.4          ## Balta yerde en çok bu kadar (sn)

var clip: ReelClip
var drawn: Array[String] = []        ## Ekrana çizilen kareler, tek tek ("Reel 12")
var recording := false
var was_reeling := false             ## Bu fizik karesine parry sersemi olarak mı girdi
var landed: Array[bool] = []         ## Değen her vuruş: o anda parry sersemi miydi


func _play() -> void:
	process_priority = 1000          # görünüşten sonra: çizilecek kareyi görür
	room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node.name != &"Kormos") or node is TrainingDummy or node.name == &"StepLow":
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	kormos = room.get_node("Kormos") as Kormos
	add_child(room)
	parry = player.parry
	rules = parry.settings
	clip = kormos.visual.reel_clip
	kormos.state_changed.connect(func(s: Kormos.State) -> void: entered[s] = clock)
	kormos.hurtbox.hit_received.connect(func(_hit: HitData) -> void: landed.append(was_reeling))
	await _frames(5)
	if "sigar" in OS.get_cmdline_user_args():
		await _measure_fit()
		get_tree().quit()
		return
	await _check_setting()
	_check_sheet()
	await _check_order()
	await _check_combo()
	await _check_fit()
	await _check_hits()
	await _check_late_heavy()
	await _check_short()
	await _check_fallen_death()
	await _check_closed()
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _process(delta: float) -> void:
	super(delta)
	if recording:
		drawn.append("%s %d" % [_shown(), _frame_of(kormos.visual.figure.get_node(_shown()) as Node2D)])


func _physics_process(delta: float) -> void:
	super(delta)
	if kormos:
		was_reeling = kormos._parry != null


func _record() -> void:
	drawn.clear()
	recording = true


## Çizilen karelerin sırası: [ad, kaç kez]
func _runs() -> Array[Array]:
	var runs: Array[Array] = []
	for item: String in drawn:
		if runs.is_empty() or runs[-1][0] != item:
			runs.append([item, 0])
		runs[-1][1] += 1
	return runs


func _reel_frames() -> Array[int]:
	var list: Array[int] = []
	for run: Array in _runs():
		if (run[0] as String).begins_with("Reel"):
			list.append((run[0] as String).to_int())
	return list


func _hit(knockback: float, damage: int = 1) -> void:
	kormos.hurtbox.receive_hit(HitData.create(damage, 1.0, knockback, 0.0))


## Karşılar, duraksama bitene dek bekler
func _parried(hp: int = 20) -> void:
	var met := await _meet(-0.05)
	if not met:
		_check("balta karsilandi", false)
	kormos.hp = hp


func _left_is(left: float) -> void:
	await _until(func() -> bool: return kormos._timer <= left + 0.001)


func _check_setting() -> void:
	var plain := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	_check("Kormos sahnesinde acik: her yerde yeni tepki", (plain.get_node("Visual") as KormosVisual).parry_reel)
	_check("  sersemlik kendisinin (0,8); parry ayarindaki 1,9 otekiler icin durur", is_equal_approx(plain.parry_stagger, STAGGER) and rules.stagger_time == 1.9, plain.parry_stagger)
	_check("test odasindaki de oyle", kormos.visual.parry_reel and is_equal_approx(kormos.parry_stagger, STAGGER))
	var texts := room.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	_check("  Y tusu ve yazisi yok", room.find_children("*", "KormosReelSwitch", true, false).is_empty() and not texts.any(func(text: String) -> bool: return text.contains("[Y]") or text.contains("parry:")), texts)
	var event := InputEventKey.new()
	event.physical_keycode = KEY_Y
	event.pressed = true
	Input.parse_input_event(event)
	await _frames(2)
	event = event.duplicate() as InputEventKey
	event.pressed = false
	Input.parse_input_event(event)
	await _frames(2)
	_check("  Y'ye basmak hicbir seyi degistirmez", kormos.visual.parry_reel and is_equal_approx(kormos.parry_stagger, STAGGER))
	plain.position = Vector2(1100.0, FLOOR_Y)
	room.add_child(plain)
	_check("  sonradan gelende de", plain.visual.parry_reel and is_equal_approx(plain.parry_stagger, STAGGER))
	plain.queue_free()
	var full := (load(ROOM) as PackedScene).instantiate()
	add_child(full)
	await _frames(3)
	var enemies := full.get_node("HUDLayer/EnemySwitch") as EnemySwitch
	var opened: Array[bool] = []
	for i in enemies.sets.size():
		enemies.choose(i)
		await _frames(2)
		for node: Node in full.get_children():
			if node is Kormos and not node.is_queued_for_deletion():
				opened.append((node as Kormos).visual.parry_reel)
	_check("  F3 ile gelenlerde de", opened.size() >= 3 and not opened.has(false), opened)
	full.queue_free()
	await _frames(2)


## Denemeden sonra Körmös'ün kendi ayarı
func _new_reaction() -> void:
	kormos.visual.parry_reel = true
	kormos.parry_stagger = STAGGER


func _check_sheet() -> void:
	var sprite := kormos.visual.reel_figure.get_node("Body") as Sprite2D
	var sheet := sprite.texture.get_image()
	var cell := Vector2i(sheet.get_width() / sprite.hframes, sheet.get_height() / sprite.vframes)
	var count := clip.flinch_frame() + clip.flinch_times.size() + 4
	var grounded := true
	for i in count:
		grounded = grounded and sheet.get_region(Rect2i(Vector2i(i % sprite.hframes, i / sprite.hframes) * cell, cell)).get_used_rect().end.y + sprite.offset.y == 0.0
	_check("26 kare, hepsinde ayak yerde", count == 26 and grounded, count)
	_check("goz isigi resmi yok", kormos.visual.reel_figure.get_child_count() == 1)


## Parry ve bekleme: donma, savrulma, döngü, toparlanma, duruş
func _check_order() -> void:
	await _parried()
	_record()
	var pose := kormos.visual
	var held := 0
	while parry.frozen:
		held += int(_shown() == "Attack" and _frame_of(pose.attack_figure) == pose.clash_frame)
		await _frames(1)
	_check("carpma donmasi 0,18 sn, ayni kare", absi(held - roundi(rules.hitstop * 60.0)) <= 1, held)
	var began := clock
	var lit := false
	while kormos.state == Kormos.State.STAGGER:
		lit = lit or pose.eyes_lit()
		await _frames(1)
	var lasted := clock - began
	await _frames(3)
	recording = false
	_check("sersemlik %.2f sn" % STAGGER, _near(lasted, STAGGER), "%.3f" % lasted)
	_check("goz yanmaz", not lit)
	var order := _reel_frames()
	var throws := clip.throw_frames.size()
	var rise := clip.recover_frames.size()
	var loops := order.slice(throws, -rise)
	var turning := loops.size() > 1
	for i in loops.size():
		turning = turning and loops[i] == DAZE + i % clip.daze_times.size()
	_check("sira: savrulma, dongu, dogrulma; kare atlamaz", order.slice(0, throws) == Array(clip.throw_frames) and turning and order.slice(-rise) == Array(clip.recover_frames), order)
	var runs := _runs().filter(func(run: Array) -> bool: return (run[0] as String).begins_with("Reel"))
	var worst := 0.0
	var intro := 0
	var outro := 0
	for i in runs.size():
		var wanted := 0.0
		if i < throws:
			intro += runs[i][1]
			wanted = clip.throw_times[i]
		elif i >= runs.size() - rise:
			outro += runs[i][1]
			wanted = clip.recover_times[i - runs.size() + rise]
		else:
			wanted = clip.daze_times[order[i] - DAZE]
		if i != runs.size() - rise - 1:          # döngünün son karesini doğrulma keser
			worst = maxf(worst, absf(runs[i][1] / 60.0 - wanted))
	_check("kareler kendi suresinde", worst < 0.02, "%.3f" % worst)
	_check("savrulma ve tutunma %.2f sn, dogrulma %.2f sn" % [clip._length(clip.throw_times), clip._length(clip.recover_times)], absi(intro - roundi(clip._length(clip.throw_times) * 60.0)) <= 1 and absi(outro - roundi(clip._length(clip.recover_times) * 60.0)) <= 1, [intro, outro])
	var landing := drawn.find("Reel %d" % GROUNDED)
	var planted := (drawn.find("Reel %d" % RAISED) - landing) / 60.0
	_check("balta yerde %.2f sn, en cok %.2f" % [planted, GROUND], planted <= GROUND + 0.001 and snappedf(planted, 0.1) == GROUND, planted)
	print("      carpmadan baltanin yere inisine %.2f sn" % (landing / 60.0))
	var last := drawn.rfind("Reel 25")
	_check("durusa sersemlik bitince varir", drawn[last + 1] == "Stance 0" and not drawn.slice(0, last).has("Stance 0"), drawn.slice(last + 1))


## Savrulurken ve toparlanırken yalnız parlar; döngüde i0, i1, sonra 5. kareden sürer
func _check_hits() -> void:
	for knockback: float in [LIGHT, HEAVY]:
		var name := "hafif" if knockback == LIGHT else "sert"
		for left: float in [kormos.parry_stagger - 0.05, kormos.parry_stagger - 0.15, clip._length(clip.recover_times) - 0.08, 0.17]:
			await _parried()
			await _thaw()
			await _left_is(left)
			var before := _frame_of(kormos.visual.reel_figure)
			_record()
			_hit(knockback)
			await _frames(1)
			var flashed := (kormos.visual._material.get_shader_parameter(&"overlay_amount") as float) > 0.5
			await _frames(8)
			recording = false
			var order := _reel_frames()
			var path := Array(clip.throw_frames) + range(DAZE, 20) + Array(clip.recover_frames)
			var part := path.slice(path.find(order[0])) if left > kormos.parry_stagger * 0.5 else path.slice(path.rfind(order[0]))
			var forward := path.has(before) and part.slice(0, order.size()) == Array(order)
			_check("%s vurus, kalan %.2f: yalniz parlar, siradaki kare gelir" % [name, left], forward and flashed, [before, order])
		await _parried()
		await _thaw()
		await _left_is(kormos.parry_stagger - 0.25)
		_record()
		_hit(knockback)
		await _frames(20)
		recording = false
		var runs := _runs()
		var names := runs.map(func(run: Array) -> String: return run[0])
		var at := names.find("Reel 20")
		_check("%s vurus dongude: i0, i1, sonra dongunun 5. karesi" % name, at in [0, 1] and names.slice(at, at + 3) == ["Reel 20", "Reel 21", "Reel 15"], runs)
		_check("  irkilme 0,11 sn", at >= 0 and absi(runs[at][1] + runs[at + 1][1] - 7) <= 1)


## Tam kombo: savrulma bir kez, ayakta darbe karesi hiç; hangi vuruşlar irkiltiyor
func _check_combo() -> void:
	for reaction: float in [0.0, 0.05]:
		await _parried()
		if reaction == 0.0:
			_check("karsilik vurusunun yaklastirma suresi sersemlik kadar", absf(parry._riposte - kormos.parry_stagger) < 0.02, "%.3f" % parry._riposte)
		_record()
		await _thaw()
		var hp := kormos.hp
		await _wait(reaction)
		for i in 3:
			await _strike()
		await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
		recording = false
		var order := _reel_frames()
		var first := clip.throw_frames[0]
		var rise := clip.recover_frames.size()
		var late := order.slice(order.find(9) + 1, -rise)
		_check("%d ms tepkiyle tam kombo: tepki bastan baslamaz, eski kare karismaz" % int(reaction * 1000.0), order.count(first) == 1 and late.all(func(f: int) -> bool: return f >= DAZE and f < 22) and Array(order.slice(-rise)) == Array(clip.recover_frames) and hp - kormos.hp == 4 and not drawn.any(func(item: String) -> bool: return item.begins_with("Hurt")), order)
		_check("  irkilten vurus: %d / 3" % order.count(20), order.count(20) >= 1)      # doğrulurken gelen vuruş yalnız parlar


## Karşıladıktan `delay` sn sonra başlayan kusursuz robot: `strikes` vuruş, sonuncunun tuşu bırakılmaz, ağır vuruş ondan çıkar.
## Değen her vuruş sersemken mi değdi
func _fit(delay: float, strikes: int) -> Array[bool]:
	await _parried(50)
	await _thaw()
	await _wait(delay)
	landed.clear()
	for i in strikes - 1:
		await _strike()
	await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())
	_press(&"attack")
	var limit := clock + 1.5                         # ayılan Körmös vurursa ağır vuruş hiç çıkmaz
	await _until(func() -> bool: return clock > limit or (player.combat.move == PlayerCombat.Move.HEAVY and player.combat.phase == PlayerCombat.Phase.RECOVERY))
	_release(&"attack")
	var hits := landed.duplicate()
	await _wait(0.5)
	return hits


## strikes vuruşun kaçı ve ağır vuruş: `upto` vuruş da sersemken değdi mi
func _fits(delay: float, strikes: int, upto: int) -> bool:
	var hits := await _fit(delay, strikes)
	return hits.size() >= upto and not hits.slice(0, upto).has(false)


func _check_fit() -> void:
	_check("hemen baslayana tam kombo sigar", await _fits(0.0, 3, 3))
	_check("0,25 sn gec baslayana iki vurus sigar", await _fits(0.25, 2, 2))


## En geç kaç sn sonra başlanırsa sığar (kare kare); -1: hemen başlayana da sığmaz
func _measure_fit() -> void:
	for item: Array in [["bir vurus", 1, 1], ["iki vurus", 2, 2], ["bir vurus + agir vurus", 1, 2], ["tam kombo", 3, 3], ["iki vurus + agir vurus", 2, 3], ["tam kombo + agir vurus", 3, 4]]:
		var best := -1
		for step in 100:
			if not await _fits(step / 60.0, item[1], item[2]):
				break
			best = step
		print("SIGMA %s: en gec %s" % [item[0], "%.2f sn" % (best / 60.0) if best >= 0 else "SIGMAZ"])


## Toparlanırken sert vuruş sersemliği 0,3 sn'ye uzatır (eski kural): doğrulmuş gövde yeniden çökmez
func _check_late_heavy() -> void:
	await _parried()
	await _thaw()
	await _left_is(0.12)
	var before := _frame_of(kormos.visual.reel_figure)
	_record()
	_hit(HEAVY)
	var began := clock
	await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
	recording = false
	var order := _reel_frames()
	var path := Array(clip.recover_frames)
	_check("dogrulurken sert vurus: sure uzar, geri cokmez", _near(clock - began, 0.3) and Array(order) == path.slice(path.find(before)), [order, "%.3f" % (clock - began)])


func _check_short() -> void:
	for time: float in [0.45, 0.75]:
		var short := rules.duplicate() as ParrySettings
		short.stagger_time = time
		kormos.parry_stagger = 0.0
		kormos.stats.parry_feel = short
		await _parried()
		await _thaw()
		_record()
		await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
		recording = false
		var reeled := _reel_frames().size() > 0
		_check("%.2f sn'lik parry sersemligi: %s" % [time, "yeni tepki" if time == 0.75 else "eski darbe klibi"], reeled == (time == 0.75), _runs().slice(0, 4))
	kormos.stats.parry_feel = null
	_new_reaction()
	await _reset(-200.0)
	_record()
	_hit(HEAVY)
	await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
	recording = false
	_check("siradan sersemleme (0,3 sn) eski klip", _reel_frames().is_empty() and drawn.has("Hurt 1"), _runs())


## [ne zaman, kalan süre, çökük mü]
func _check_fallen_death() -> void:
	for item: Array in [["savrulurken", 0.7, false], ["yeni cokmusken", 0.56, true], ["sersemken", 0.4, true], ["baltayi sokerken", 0.26, true], ["dogrulurken", 0.12, false]]:
		await _parried(1)
		await _thaw()
		await _left_is(item[1])
		_hit(HEAVY)
		await _frames(1)
		var visual := kormos.visual
		var body := visual.reel_figure if item[2] else visual.hurt_figure
		var frame := 20 if item[2] else visual.hurt_clip.hold_frame
		_check("%s olur: %s" % [item[0], "cokuk irkilme karesi" if item[2] else "eski darbe karesi"], kormos.dead and body.visible and _frame_of(body) == frame and not visual.eyes_lit(), _shown())
		var died := clock
		var steady := true
		var burning := false
		while clock - died < 1.3 and not _gone(kormos):
			steady = steady and body.visible and _frame_of(body) == frame
			burning = burning or (body.get_node("Body") as Sprite2D).material == visual.ash_dissolve._material
			await _frames(1)
		_check("  o kareden kule doner, 1,2 sn'de biter", steady and burning and clock - died > 0.9 and clock - died < 1.24, "%.2f" % (clock - died))
		player.place_at(Vector2(160.0, FLOOR_Y))
		await _until(func() -> bool: return not kormos.dead)
		_check("  yeniden dogunca tam gorunur", _whole(kormos) and not visual.reel_figure.visible and visual.reel_figure.get_node("Body").material == visual.stance.get_node("Body").material)


## Kapalıyken (24 Aralık öncesi) hiçbir karesi görünmez
func _check_closed() -> void:
	kormos.visual.parry_reel = false
	kormos.parry_stagger = 0.0
	await _parried()
	_record()
	await _thaw()
	await _wait(0.6)
	_hit(LIGHT)
	await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
	recording = false
	_check("kapaliyken eski tepki: darbe klibi, en acik karede bekler", _reel_frames().is_empty() and drawn.count("Hurt 1") > 60, _runs())
	_new_reaction()
