extends "res://tools/demo_gameplay.gd"
## Kombo zincirinin denetimi (pencere açmaz): üç kural açıkken ve kapalıyken, test odasındaki anahtar, ana oyunda açık olduğu.
## godot --headless --fixed-fps 60 --path . res://tools/check_chain.tscn   (APPDATA yolunda kut_demo olmalı). Ölçüm: measure_chain.

const ROOM := "res://scenes/test_room.tscn"
const KORMOS := "res://scenes/kormos.tscn"
const FLOOR_Y := 238.0
const SPOT := 900.0                  ## Düz ve açık zemin: 784–1108
const BRIDGE := Vector2(1024.0, 136.0)       ## Köprünün sağ ucu, üstü
const BLOCK_FACE := 1108.0           ## Yerdeki engelin sol yüzü
const HALF := 7.0                    ## Çırağın gövdesinin yarısı

var room: Node
var switch: ChainSwitch
var hold: HoldSwitch
var targets: Array[Enemy] = []
var strikes: Array[Dictionary] = []          ## Başlayan vuruşlar: index, move, at, x, facing
var dashes := 0
var dash_end := 0.0                 ## Son dash'in bittiği x
var clock := 0.0                     ## Oyun süresi: vuruş duraksaması sayılmaz
var ticks := 0                       ## Fizik karesi: duraksama dahil
var passed := 0
var failed := 0
var _was := PlayerCombat.Phase.NONE


func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > 1200 * FPS:
		print("TAKILDI: süre doldu")
		get_tree().quit(1)


func _physics_process(delta: float) -> void:
	clock += delta
	ticks += 1
	if player == null or not player.is_node_ready():
		return
	var combat := player.combat
	if combat.phase == PlayerCombat.Phase.STARTUP and _was != PlayerCombat.Phase.STARTUP:
		strikes.append({"index": combat._index, "move": combat.move, "at": clock, "x": player.global_position.x, "facing": combat.facing})
	_was = combat.phase


func _play() -> void:
	await _open_room()
	await _check_switch()
	for on: bool in [true, false]:
		print("--- zincir %s ---" % ("acik" if on else "kapali"))
		switch.set_on(on)
		await _check_order(on)
		await _check_resets(on)
		await _check_parry_order(on)
		await _check_lunge(on)
		await _check_turn(on)
		await _check_late(on)
		await _check_memory(on)
	switch.set_on(true)
	await _check_edges()
	await _check_crossing()
	await _check_inside()
	await _check_glide()
	await _check_old_presses()
	_check_main_game()
	await _check_fight_key()
	_finish()


func _finish() -> void:
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _open_room() -> void:
	room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if node is Enemy or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	switch = room.get_node("HUDLayer/ChainSwitch") as ChainSwitch
	hold = room.get_node("HUDLayer/HoldSwitch") as HoldSwitch
	add_child(room)
	player.dash.started.connect(func() -> void: dashes += 1)
	player.dash.ended.connect(func() -> void: dash_end = player.global_position.x)
	await _frames(5)


func _check(label: String, ok: bool, value: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("%s  %s  %s" % ["gecti" if ok else "KALDI", label, value])


## Dinlenmiş, tam can, yerde; sahne boş
func _fresh(x: float = SPOT, facing: float = 1.0, y: float = FLOOR_Y) -> void:
	_release_all()
	_release(&"parry")
	await _until(func() -> bool: return not player.parry.frozen and player.state != Player.State.DEAD)
	for enemy: Variant in targets:
		if is_instance_valid(enemy):
			enemy.queue_free()
	targets.clear()
	Engine.time_scale = 1.0
	await _frames(2)
	player.on_room_entered()
	player.combat.end(false)
	player.combat.drop_buffer()
	player.combat.cancel_charge()
	player.combat._rest_timer = 0.0
	player.state = Player.State.MOVE
	player.place_at(Vector2(x, y))
	player.health.fill()
	player._iframe_timer = 0.0
	player.dash._buffer_timer = 0.0
	player.dash._cooldown_timer = 0.0
	player.dash._last_tap_timer = 0.0
	player.facing = facing
	await _frames(3)
	strikes.clear()
	dashes = 0


## Kıpırdamayan, ölmeyen düşman
func _stand(x: float, y: float = FLOOR_Y) -> Enemy:
	var enemy := (load(KORMOS) as PackedScene).instantiate() as Enemy
	enemy.position = Vector2(x, y)
	enemy.max_hp = 999
	room.add_child(enemy)
	enemy.set_physics_process(false)
	targets.append(enemy)
	return enemy


func _stage(_label: String) -> void:
	pass


func _idle() -> void:
	await _until(func() -> bool: return player.state == Player.State.MOVE and not player.combat.is_attacking())


## Vuruşun toparlanması başlayınca (ya da darbe onu kesince) döner
func _strike_once() -> void:
	var before := strikes.size()
	await _tap(&"attack")
	for i in 40:
		if strikes.size() > before:
			break
		await _frames(1)
	await _strike_done()


func _strike_done() -> void:
	await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())


func _dash_through(direction: StringName = &"") -> void:
	if direction:
		_press(direction)
	await _tap(&"dash")
	await _until(func() -> bool: return player.state != Player.State.DASH)
	if direction:
		_release(direction)


func _next_index() -> int:
	var before := strikes.size()
	await _tap(&"attack")
	for i in 30:
		if strikes.size() > before:
			return strikes[before]["index"]
		await _frames(1)
	return -1


# ---------------- Kural A ----------------

func _check_order(on: bool) -> void:
	for count in [1, 2, 3]:
		await _fresh()
		for i in count:
			await _strike_once()
		await _dash_through()
		var next := await _next_index()
		var wanted: int = count % 3 if on else 0
		_check("%d vurus, dash: siradaki %d. vurus" % [count, wanted + 1], next == wanted, next + 1)
	for pause: float in [0.2, 0.3]:
		await _fresh()
		await _strike_once()
		await _strike_once()
		await _dash_through()
		await _wait(pause)
		var next := await _next_index()
		var wanted := 2 if on and pause < 0.25 else 0
		_check("dash'ten %d ms sonra: %d. vurus" % [int(pause * 1000.0), wanted + 1], next == wanted, next + 1)
	# Vuruş kendiliğinden bitti, sıranın süresi işlerken dash
	await _fresh()
	await _strike_once()
	await _strike_once()
	await _idle()
	await _wait(0.1)
	await _dash_through()
	var late := await _next_index()
	_check("biten vurustan sonra dash: %s" % ("sira durur" if on else "sira silinir"), late == (2 if on else 0), late + 1)
	# Sıra yokken dash sıra doğurmaz
	await _fresh()
	await _strike_once()
	await _wait(0.8)
	await _dash_through()
	_check("eski kombodan sonra dash: bastan", await _next_index() == 0)


func _check_resets(on: bool) -> void:
	for how: StringName in [&"ziplama", &"havada vurus", &"asagi vurus", &"agir vurus", &"darbe", &"dash sonrasi darbe", &"havada dash"]:
		await _fresh()
		await _strike_once()
		if how != &"havada dash":
			await _strike_once()
		match how:
			&"ziplama":
				await _jump(0.02)
			&"havada vurus":
				_press(&"jump")
				await _wait(0.1)
				_release(&"jump")
				await _tap(&"attack")
				await _until(player.is_on_floor)
			&"asagi vurus":
				_press(&"jump")
				await _wait(0.15)
				_release(&"jump")
				_press(&"move_down")
				await _tap(&"attack")
				_release(&"move_down")
				await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.SLAM and player.combat.in_recovery())
			&"agir vurus":
				await _heavy()
				await _until(func() -> bool: return not player.combat.is_attacking())
			&"darbe":
				player.take_damage(1, player.global_position.x + 10.0)
				await _until(func() -> bool: return player.state == Player.State.MOVE and player.is_on_floor())
			&"dash sonrasi darbe":
				await _dash_through()
				player.take_damage(1, player.global_position.x + 10.0)
				await _until(func() -> bool: return player.state == Player.State.MOVE and player.is_on_floor())
			&"havada dash":
				await _idle()
				_press(&"jump")
				await _frames(3)
				await _dash_through()
				_release(&"jump")
				_check("  havada dash sirayi silmis", player.combat._grace_timer <= 0.0 or not on, player.combat._grace_timer)
				await _until(player.is_on_floor)
		var next := await _next_index()
		_check("%s: sira bastan" % how, next == 0, next + 1)


func _check_parry_order(on: bool) -> void:
	# [önce kaç vuruş, parry hangi aşamada, açıkken beklenen]
	for item: Array in [[1, PlayerCombat.Phase.RECOVERY, 1], [2, PlayerCombat.Phase.RECOVERY, 2], [3, PlayerCombat.Phase.RECOVERY, 0], [3, PlayerCombat.Phase.STARTUP, 2]]:
		await _fresh()
		for i in item[0] - 1:
			await _strike_once()
		await _tap(&"attack")
		await _until(func() -> bool: return strikes.size() == item[0] and player.combat.phase == item[1])
		await _tap(&"parry")
		_check("%d. vurusun %s parry keser" % [item[0], "hazirligini" if item[1] == PlayerCombat.Phase.STARTUP else "toparlanmasini"], not player.combat.is_attacking() and player.parry.is_open())
		await _until(func() -> bool: return not player.parry.blocks_attack())
		await _wait(0.15)
		var next := await _next_index()
		_check("  bosa parry, sonra: %d. vurus" % ((item[2] if on else 0) + 1), next == (item[2] if on else 0), next + 1)
	# Karşılanan balta: donma bitince sıra durur
	await _fresh()
	await _strike_once()
	await _strike_once()
	await _tap(&"parry")
	var enemy := _stand(player.global_position.x + 30.0)
	await _frames(1)
	var hit := HitData.create(1, -1.0, 0.0, enemy.global_position.x)
	hit.attacker = enemy
	player.hurtbox.receive_hit(hit)
	_check("balta karsilandi", player.parry.frozen and player.health.is_full())
	await _until(func() -> bool: return not player.parry.frozen)
	await _wait(0.1)
	var after := await _next_index()
	_check("karsiladiktan sonra: %d. vurus" % (3 if on else 1), after == (2 if on else 0), after + 1)


# ---------------- Kural B ----------------

## Dash'in `at`. karesinde vuruşa basar; vuruş toparlanana kadar bekler. Dönen: dash bittiği andan ilk vuruş karesine, kare
func _dash_strike(direction: StringName, at: int, turn: StringName = &"") -> int:
	if direction:
		_press(direction)
	_press(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH)
	await _frames(at)
	_press(&"attack")
	if direction:
		_release(direction)
	if turn:
		_press(turn)
	await _until(func() -> bool: return player.state != Player.State.DASH)
	var wait := 0
	while strikes.is_empty() and player.combat.phase != PlayerCombat.Phase.STARTUP:
		wait += 1
		await _frames(1)
	_release(&"attack")
	_release(&"dash")
	await _until(func() -> bool: return player.combat.in_recovery() or player.state != Player.State.ATTACK)
	if turn:
		_release(turn)
	return wait


func _check_lunge(on: bool) -> void:
	# Yerinde vuruşun kendi yolu
	var own: Array[float] = []
	for index in 3:
		await _fresh()
		for i in index:
			await _strike_once()
		await _idle()
		var from := player.global_position.x
		await _strike_once()
		own.append(player.global_position.x - from)
	for index in 3:
		await _fresh()
		for i in index:
			await _strike_once()
		strikes.clear()
		var wait := await _dash_strike(&"", 4)
		var got: Dictionary = strikes[0]
		var went := player.global_position.x - dash_end
		_check("dash icinde vurus: %d. vurus, %s" % [index + 1 if on else 1, "ara vermeden" if on else "bir kare sonra"], got["index"] == (index if on else 0) and wait == (0 if on else 1), "%d. vurus, %d kare" % [got["index"] + 1, wait])
		if on:
			_check("  yaklasik 20 birim daha sokulur", absf(went - own[index] - 20.0) < 3.5, "%.1f - %.1f" % [went, own[index]])
	# Dash'in her karesinde basış aynı sonucu verir, hasar artmaz
	var early := 0
	for at in 8:                              # basış bir kare sonra görülür: sonuncusu dash'in son karesi
		await _fresh()
		var enemy := _stand(player.global_position.x + 98.0)
		await _frames(2)
		var wait := await _dash_strike(&"", at)
		early += int(wait == (0 if on else 1) and enemy.hp == 998)
		await _wait(0.1)
	_check("dash'in her karesinde basis: vurus cikar, 1 hasar", early == 8, early)


## İçinden geçilen düşmana dönüp son vuruş: yön tuşu belirler
func _check_turn(on: bool) -> void:
	var hits := ""
	var landed := 0
	for gap in range(8, 46, 4):
		await _fresh()
		await _strike_once()
		await _strike_once()
		var enemy := _stand(player.global_position.x + gap)
		await _frames(1)
		strikes.clear()
		await _dash_strike(&"move_right", 4, &"move_left")
		var hit: bool = enemy.hp == 999 - (2 if on else 1)
		landed += int(hit)
		hits += "%d:%s " % [gap, "+" if hit else "-"]
		_check("  %d birimden gecip donus: sola, %d. vurus" % [gap, 3 if on else 1], strikes[0]["facing"] == -1.0 and strikes[0]["index"] == (2 if on else 0), strikes[0])
	if on:
		_check("gecilen dusmana donen son vurus her mesafede deger", landed == 10, hits)
	else:
		print("olcum  kapali: gecip donen vurus (mesafe:degdi)  ", hits)


## Dash bittikten `late` kare sonra vuruş. before: basıştan önce yapılacak iş. Dönen: vuruş başlayınca hazırlıkta alınan yol
func _late_strike(late: int, turn: StringName = &"", before: Callable = Callable()) -> float:
	await _dash_through(&"move_right")
	if turn:
		_press(turn)
	if before.is_valid():
		before.call()
	await _frames(late)
	strikes.clear()
	_press(&"attack")
	for i in 20:
		if not strikes.is_empty():
			break
		await _frames(1)
	_release(&"attack")
	var from := player.global_position.x
	if not strikes.is_empty():
		from = strikes[0]["x"]
	await _until(func() -> bool: return player.combat.phase != PlayerCombat.Phase.STARTUP)
	var went := absf(player.global_position.x - from)
	await _strike_done()
	_release_all()
	return went


## Dash'ten az sonra basılan vuruş
func _check_late(on: bool) -> void:
	if on:
		var landed := ""
		var count := 0
		for late in 7:
			for gap: float in [16.0, 18.0, 20.0]:
				await _fresh()
				await _strike_once()
				await _strike_once()
				var enemy := _stand(player.global_position.x + gap)
				await _frames(1)
				await _late_strike(late, &"move_left")
				count += int(enemy.hp == 997)
				landed += "%d/%d:%s " % [late, int(gap), "+" if enemy.hp == 997 else "-"]
		_check("gec basis: 16-20 birimden gecilen dusmana donen son vurus deger", count == 21, landed)
	# Atılma çıkmaması gerekenler: vuruş dash'siz hâlindeki kadar yol alır
	var runs := func(_late: int) -> void: _press(&"move_right")
	for item: Array in [["onunde dusman yok", 2, 0.0, Callable()], ["yurumeye baslamis, onu bos", 3, 0.0, runs.bind(0)], ["sure dolmus, dusman onunde", 11, 45.0, Callable()]]:
		await _fresh()
		if item[2]:
			_stand(player.global_position.x + 67.5 + item[2])
		await _frames(1)
		var went := await _late_strike(item[1], &"", item[3])
		_check("gec basis, %s: atilma yok" % item[0], went < 8.0 and not strikes.is_empty(), "%.1f" % went)
	# Zıplayan: vuruş havada çıkar, ileri atılmaz
	await _fresh()
	_stand(player.global_position.x + 67.5 + 45.0)
	await _frames(1)
	await _late_strike(2, &"", func() -> void: _press(&"jump"))
	_check("gec basis, ziplamis: havada vurus, atilma yok", strikes[0]["move"] == PlayerCombat.Move.AIR and not player.chain._lunging, strikes[0])
	await _until(player.is_on_floor)


## Sokulma ilk iki karede biter, o sırada dash duruşu görünür; vuruş alanı her zamanki karede açılır
func _check_glide() -> void:
	for index in 3:
		var opened: Array[int] = []
		for from_dash: bool in [false, true]:
			await _fresh()
			for i in index:
				await _strike_once()
			if from_dash:
				_press(&"dash")
				await _until(func() -> bool: return player.state == Player.State.DASH)
				await _frames(4)
			else:
				await _idle()
			_press(&"attack")
			await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.STARTUP)
			_release_all()
			var wait := 0
			var path: Array[float] = []
			var shown: StringName = player.visual.clip.clip_name
			while player.combat.phase == PlayerCombat.Phase.STARTUP:
				var x := player.global_position.x
				await _frames(1)
				wait += 1
				path.append(absf(player.global_position.x - x))
			opened.append(wait)
			if from_dash:
				var late_path := 0.0
				for i in range(1, path.size() - 1):
					late_path += path[i]
				_check("%d. vurus: yol ilk iki karede biter, ilkinde dash durusu" % (index + 1), path[0] > 8.0 and late_path < 0.1 and shown == &"dash", [path, shown])
		_check("%d. vurus: vurus alani ayni karede acilir" % (index + 1), opened[0] == opened[1], opened)


## Yer: köprünün ucu, engelin yüzü. Dash'in bittiği yer uca göre kaydırılır
func _check_edges() -> void:
	var fell := 0
	var hung := 0
	for start in range(66, 100, 2):
		await _fresh(BRIDGE.x - start, 1.0, BRIDGE.y)
		for i in 2:
			await _strike_once()
		var ends := player.global_position.x + 67.5
		if ends > BRIDGE.x:
			continue                                 # dash'in kendisi uca varıyor
		strikes.clear()
		await _dash_strike(&"", 4)
		await _wait(0.3)
		fell += int(not player.is_on_floor() or player.global_position.y > BRIDGE.y + 1.0)
		hung += int(player.global_position.x > BRIDGE.x)
	_check("kenardan asagi atmaz, govdenin ortasi zeminde kalir", fell == 0 and hung == 0, [fell, hung])
	var buried := 0
	for start in range(70, 110, 3):
		await _fresh(BLOCK_FACE - start)
		await _dash_strike(&"", 4)
		buried += int(player.global_position.x > BLOCK_FACE - HALF + 0.1)
	_check("duvara gomulmez", buried == 0, buried)
	await _fresh(BLOCK_FACE - 30.0)
	await _dash_strike(&"", 1)
	_check("duvarda biten dash'ten vurus cikar", strikes.size() == 1 and player.global_position.x <= BLOCK_FACE - HALF + 0.1, player.global_position.x)


func _check_crossing() -> void:
	for index in 3:
		var crossed := 0
		var missed := 0
		for gap in range(70, 116, 3):
			await _fresh(820.0)
			for i in index:
				await _strike_once()
			var enemy := _stand(player.global_position.x + gap)
			await _frames(1)
			await _dash_strike(&"", 4)
			crossed += int(player.global_position.x > enemy.global_position.x)
			missed += int(enemy.hp == 999)
		_check("%d. vurus: 70-115 birimdeki dusmana deger, obur yanina gecmez" % (index + 1), crossed == 0 and missed == 0, [crossed, missed])


## Dash düşmanın gövdesinin içinde, ortasını az geçerek bitti: atılıp içinden çıkmaz, vuruş değer
func _check_inside() -> void:
	var landed := 0
	for past in range(-6, 7, 3):
		await _fresh()
		var boar := (load("res://scenes/boar.tscn") as PackedScene).instantiate() as Enemy
		boar.position = Vector2(SPOT + 67.5 - past, FLOOR_Y)
		boar.max_hp = 999
		room.add_child(boar)
		boar.set_physics_process(false)
		targets.append(boar)
		await _frames(1)
		await _dash_strike(&"", 4)
		landed += int(boar.hp < 999)
	_check("dash domuzun icinde biterse vurus deger", landed == 5, landed)


# ---------------- Kural C ----------------

## Vuruşun her karesinde basılan dash
func _check_memory(on: bool) -> void:
	for index in 3:
		var lost := 0
		var twice := 0
		var total := 0
		for at in 30:
			await _fresh()
			for i in index:
				await _strike_once()
			_press(&"attack")
			await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.STARTUP)
			_release(&"attack")
			await _frames(at)
			if player.combat._index != index or not player.combat.is_attacking():
				break
			total += 1
			await _tap(&"dash")
			await _wait(0.9)
			lost += int(dashes == 0)
			twice += int(dashes > 1)
		_check("%d. vurusun her karesinde dash: %s" % [index + 1, "hepsi cikar" if on else "bastakiler cikmaz"], (lost == 0) == on and twice == 0, "%d basis, %d cikmadi" % [total, lost])


func _check_old_presses() -> void:
	# Beklemesi `rest` sn sonra dolacak dash'e basılır
	for item: Array in [[0.15, true], [0.25, false], [0.4, false]]:
		await _fresh()
		player.dash._cooldown_timer = item[0]
		await _tap(&"dash")
		await _wait(0.8)
		_check("bekleme %d ms sonra doluyor: %s" % [int(item[0] * 1000.0), "dash cikar" if item[1] else "eski basis cikmaz"], dashes == int(item[1]), dashes)
	await _fresh()
	await _dash_through()
	await _tap(&"dash")
	await _wait(0.8)
	_check("dash'in hemen ardindan basis: ikinci dash cikmaz", dashes == 1, dashes)
	await _fresh()
	player.dash._cooldown_timer = 0.15
	await _tap(&"dash")
	await _tap(&"parry")
	var open := player.parry.is_open()
	await _wait(0.1)
	_check("dash'ten sonra basilan parry kesilmez", open and dashes == 0 and player.parry.is_open(), dashes)
	await _fresh()
	player.take_damage(1, player.global_position.x + 10.0)
	await _tap(&"dash")
	await _wait(0.8)
	_check("darbenin basinda basilan dash sonradan cikmaz", dashes == 0, dashes)


# ---------------- Anahtar ----------------

func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _frames(2)


func _check_switch() -> void:
	_check("test odasinda acik baslar", switch.is_on() and player.chain.is_on() and switch.text.contains("Zincir: açık"), switch.text)
	await _key(KEY_F6)
	_check("F6 kapatir", not player.chain.is_on() and switch.text.contains("Zincir: kapalı"), switch.text)
	await _key(KEY_F6)
	_check("F6 acar", player.chain.is_on() and switch.text.contains("Zincir: açık"), switch.text)


func _check_main_game() -> void:
	var world := (load(GAME) as PackedScene).instantiate()
	var plain := (world as GameWorld).player_scene.instantiate()
	var chain := plain.get_node("Chain") as PlayerChain
	_check("ana oyunda acik, data/player_chain.tres dosyasindan", chain.is_on() and chain.rules.resource_path == "res://data/player_chain.tres")
	chain.rules = chain.rules.duplicate() as ChainRules
	chain.rules.enabled = false
	_check("  dosyadaki enabled kapatir", not chain.is_on() and chain.link_time() == 0.0 and chain.dash_memory() == 0.0)
	plain.free()
	world.free()


## Düşmanları yerinde duran ikinci bir oda: F7 kurar, ölenler gelmez, F7 yeniden kurar
func _check_fight_key() -> void:
	room.queue_free()
	player = null
	await _frames(2)
	var full := (load(ROOM) as PackedScene).instantiate()
	add_child(full)
	await _frames(5)
	var enemies := func() -> Array: return full.get_children().filter(func(node: Node) -> bool: return node is Enemy and not (node as Enemy).dead)
	var them := (full.get_node("HUDLayer/EnemySwitch") as EnemySwitch)
	_check("oda eskisi gibi domuzla acilir", enemies.call().size() == 1 and enemies.call()[0] is Boar)
	await _key(KEY_F7)
	var count := func() -> Array[int]: return [enemies.call().filter(func(e: Enemy) -> bool: return e is Kormos).size(), enemies.call().filter(func(e: Enemy) -> bool: return e is Boar).size()]
	_check("F7: uc Kormos, bir domuz", count.call() == [3, 1] and them.text.contains("[F7]"), [count.call(), them.text])
	for enemy: Enemy in enemies.call():
		enemy.hurtbox.receive_hit(HitData.create(99, 1.0, 0.0, 0.0))
	await _wait(4.0)
	_check("olenler geri gelmez", count.call() == [0, 0], count.call())
	await _key(KEY_F7)
	_check("F7 yeniden kurar", count.call() == [3, 1], count.call())
	await _key(KEY_F3)
	_check("F3 sirasi bozulmaz", count.call() == [1, 1], count.call())
	full.queue_free()
	await _frames(2)
