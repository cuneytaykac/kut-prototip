extends "res://tools/check_chain.gd"
## Totem denetimi (pencere açmaz): test odasındaki anahtar, Yel Adımı, Örs, ikisi birden, ana oyunda olmadığı.
## godot --headless --fixed-fps 60 --path . res://tools/check_totem.tscn   (APPDATA yolunda kut_demo olmalı). Ölçüm: measure_totem.

signal drawn                                 ## Herkes o karenin görüntüsünü hazırladı

const BOAR := "res://scenes/boar.tscn"
const NONE := 0
const WIND := 1
const ANVIL := 2
const BOTH := 3

var slots: TotemSlots
var label: TotemSwitch
var damages: Array[int] = []                 ## Düşmana ulaşan vuruşlar
var knocks: Array[float] = []
var felt: Array[bool] = []                   ## Ağır duraksama ve sarsıntı hissi


func _process(delta: float) -> void:
	super(delta)
	drawn.emit()


func _play() -> void:
	process_priority = 100
	await _open_room()
	slots = room.get_node("Totem") as TotemSlots
	label = slots.get_node("Layer/Switch") as TotemSwitch
	player.combat.hit_landed.connect(func(step: AttackStep) -> void: felt.append(step.heavy))
	await _check_totem_switch()
	print("--- Yel Adimi ---")
	await _check_refill()
	await _check_whiff()
	await _check_air_refill()
	await _check_counting()
	print("--- Ors ---")
	await _check_kormos_opening()
	await _check_boar_opening()
	await _check_damage()
	await _check_fire()
	await _check_kills()
	await _check_glow_ends()
	print("--- ikisi, ana oyun ---")
	await _check_both()
	_check_absent()
	_finish()


func _put(path: String, x: float, hp: int = 999) -> Enemy:
	var enemy := (load(path) as PackedScene).instantiate() as Enemy
	enemy.position = Vector2(x, FLOOR_Y)
	enemy.max_hp = hp
	room.add_child(enemy)
	enemy.set_physics_process(false)
	targets.append(enemy)
	damages.clear()
	knocks.clear()
	felt.clear()
	enemy.hurtbox.hit_received.connect(func(hit: HitData) -> void:
		damages.append(hit.damage)
		knocks.append(hit.knockback))
	return enemy


## Kıpırdamadan açık durur
func _open_up(enemy: Enemy, left: float = 90.0) -> void:
	enemy.set("state", Kormos.State.STUCK if enemy is Kormos else Boar.State.PANT)
	enemy.set("_timer", left)


func _glow(enemy: Enemy) -> HotBody:
	var anvil := slots.effect_of(label.totems[1]) as Anvil
	return anvil.glow_of(enemy) if anvil else null


## Kızarma ekranda mı: o an görünen gövde resminin üstündeki kat
func _glows(enemy: Enemy) -> bool:
	return enemy.find_children("*", "Node2D", true, false).any(func(node: Node) -> bool: return node is HotBody.Coat and (node as Node2D).is_visible_in_tree())


# ---------------- Anahtar ----------------

func _check_totem_switch() -> void:
	_check("test odasinda kapali baslar", slots.equipped().is_empty() and label.text == "Totem: yok  [F1]", label.text)
	var wanted: Array[String] = ["Totem: Yel Adımı  [F1]", "Totem: Örs  [F1]", "Totem: Yel Adımı + Örs  [F1]", "Totem: yok  [F1]"]
	for i in wanted.size():
		await _key(KEY_F1)
		_check("F1: %s" % wanted[i], label.text == wanted[i] and slots.equipped().size() == [1, 1, 2, 0][i] and slots.get_child_count() == 1 + [1, 1, 2, 0][i], label.text)
	_check("oteki anahtarlar yerinde", (room.get_node("HUDLayer/EnemySwitch") as Label) != null and not (room.get_node("Damga/Layer/Switch") as DamgaSwitch).is_on())
	_check("kapaliyken vurusu dinleyen yok", player.combat.hit_aimed.get_connections().is_empty())


# ---------------- Yel Adımı ----------------

## Dash, bitince vuruş, ardından hep dash tuşu: iki dash'in başı arasındaki süre
func _second_dash(hits: bool) -> float:
	var starts: Array[float] = []
	var note := func() -> void: starts.append(clock)
	await _fresh()
	if hits:
		_put(KORMOS, SPOT + 72.0 + 24.0)
	player.dash.started.connect(note)
	_press(&"move_right")
	await _tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH)
	_release(&"move_right")
	await _tap(&"attack")
	await _until(func() -> bool: return player.combat.is_attacking())
	for i in 90:
		if starts.size() > 1:
			break
		player.dash._buffer_timer = 0.1          # tuş hep basılmış gibi
		await _frames(1)
	player.dash.started.disconnect(note)
	return starts[1] - starts[0] if starts.size() > 1 else INF


func _check_refill() -> void:
	label.choose(NONE)
	var before := await _second_dash(true)
	label.choose(WIND)
	var after := await _second_dash(true)
	_check("Totem'siz: isabetten sonra da dash 0,45 sn bekler", absf(before - 0.61) < 0.04, "%.3f" % before)
	_check("kilic degince dolar: ikinci dash vurusun toparlanmasinda cikar", after < 0.36, "%.3f" % after)
	_check("  isabet degismez: bir vurus, 1 hasar", damages == ([1] as Array[int]), damages)
	var dust := (slots.effect_of(label.totems[0]) as WindStep)._dust
	await _fresh()
	await _wait(0.5)
	_check("toz bitmis", dust.count() == 0)
	_put(KORMOS, SPOT + 24.0)
	await _strike_once()
	_check("dash zaten doluyken halka cikmaz", damages.size() == 1 and dust.count() == 0, dust.count())
	player.dash._cooldown_timer = 0.4
	await _strike_once()
	var seen := dust.count()
	_check("dolunca ayakta halka", player.dash.is_full() and seen > 30, seen)
	await _wait(0.35)
	_check("  halka 0,3 sn'de iner", dust.count() == 0, dust.count())
	await _tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH)
	await _frames(4)
	_check("dolan dash'te kul acilir", dust.count() > 0, dust.count())
	await _idle()
	await _wait(0.5)
	await _tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH)
	await _frames(4)
	_check("sonraki siradan dash'te acilmaz", dust.count() == 0, dust.count())


func _check_whiff() -> void:
	label.choose(NONE)
	var before := await _second_dash(false)
	label.choose(WIND)
	var after := await _second_dash(false)
	_check("bosa vurus doldurmaz: bekleme eskisiyle ayni", is_equal_approx(before, after) and absf(after - 0.61) < 0.04, [before, after])
	await _fresh()
	var enemy := _put(KORMOS, SPOT + 24.0)
	player.dash._cooldown_timer = 0.4
	enemy.take_burn(1)
	await _frames(2)
	_check("yanik hasari doldurmaz", not player.dash.is_full())


func _check_air_refill() -> void:
	for mode: int in [NONE, WIND]:
		label.choose(mode)
		await _fresh()
		_put(KORMOS, SPOT + 26.0)
		player.dash._cooldown_timer = 5.0
		_press(&"jump")
		await _until(func() -> bool: return player.velocity.y > 0.0 and player.global_position.y > FLOOR_Y - 50.0)
		player.dash._air_available = false
		await _tap(&"attack")
		while damages.is_empty() and not player.is_on_floor():
			await _frames(1)
		_check("havada isabet: %s" % ("hak ve bekleme geri gelir" if mode else "Totem'siz gelmez"), damages.size() == 1 and player.dash.is_full() == (mode == WIND) and not player.is_on_floor(), [damages, player.dash.is_full()])
		_release(&"jump")


func _check_counting() -> void:
	label.choose(NONE)
	var totem := label.totems[0]
	var plain := totem.settings as WindStepRules
	_check("veri dosyasinda bir isabette dolar", plain.hits == 1, plain.hits)
	var slow := plain.duplicate() as WindStepRules
	slow.hits = 3
	totem.settings = slow
	label.choose(WIND)
	await _fresh()
	_put(KORMOS, SPOT + 24.0)
	var filled: Array[bool] = []
	for i in 6:
		await _idle()
		player.global_position.x = SPOT
		player.dash._cooldown_timer = 5.0
		await _strike_once()
		filled.append(player.dash.is_full())
	_check("hits = 3: her ucuncu isabet doldurur", filled == ([false, false, true, false, false, true] as Array[bool]), filled)
	label.choose(NONE)
	label.choose(WIND)
	await _fresh()
	_put(KORMOS, SPOT + 22.0)
	_put(KORMOS, SPOT + 26.0)
	_put(KORMOS, SPOT + 24.0)
	player.dash._cooldown_timer = 5.0
	await _strike_once()
	_check("  uc dusmana degen tek savurus bir isabettir", felt.size() == 3 and not player.dash.is_full(), felt.size())
	label.choose(NONE)
	totem.settings = plain


# ---------------- Örs ----------------

## Her görüntü karesinde kızarma ile açık aynı mı; açığın süresini verir
func _follow(enemy: Enemy, open_states: Array, done: Callable) -> Array:
	var open_for := 0.0
	var wrong := 0
	var heats: Array[float] = []
	var last := clock
	for i in 400:
		await drawn
		var open: bool = enemy.get("state") in open_states
		wrong += int(_glows(enemy) != open)
		if open:
			open_for += clock - last
			heats.append(_glow(enemy).heat)
		last = clock
		if done.call():
			break
	return [open_for, wrong, heats]


func _check_kormos_opening() -> void:
	label.choose(ANVIL)
	await _fresh(SPOT - 30.0)
	var enemy := _put(KORMOS, SPOT) as Kormos
	var seen := {}
	enemy.state_changed.connect(func(s: Kormos.State) -> void: seen[s] = true)
	enemy.set_physics_process(true)
	await _until(func() -> bool: return enemy.state == Kormos.State.RAISE)
	player.global_position.x = SPOT - 90.0       # balta boşa iner
	var result := await _follow(enemy, [Kormos.State.STUCK, Kormos.State.PULL, Kormos.State.STAGGER], func() -> bool: return seen.has(Kormos.State.PULL) and enemy.state < Kormos.State.RAISE)
	var wide := enemy.tough.stuck_time + enemy.tough.pull_time
	_check("Kormos: balta saplaninca kizarir, sokunce soner", result[1] == 0 and absf(result[0] - wide) < 0.035, "%.3f sn, uymayan kare %d" % [result[0], result[1]])
	var heats: Array[float] = result[2]
	var cooling := maxi(int((wide - _glow(enemy).rules.cool_time) * FPS) - 2, 0)     # soğuma son cool_time saniyede
	_check("  tam kizil baslar, sonunda sogur", heats[0] == 1.0 and heats[cooling] == 1.0 and heats[-1] < 0.5, [heats[0], cooling, heats[-1]])
	enemy.parried(player, player.parry.settings)
	result = await _follow(enemy, [Kormos.State.STUCK, Kormos.State.PULL, Kormos.State.STAGGER], func() -> bool: return enemy.state != Kormos.State.STAGGER)
	_check("  karsilaninca: sersemligi boyunca", result[1] == 0 and absf(result[0] - enemy.parry_stagger) < 0.035 and enemy.parry_stagger == 0.8, "%.3f sn, uymayan kare %d" % [result[0], result[1]])


func _check_boar_opening() -> void:
	for how: String in ["durunca", "duvara carpinca", "karsilaninca"]:
		await _fresh(SPOT - 60.0)
		var enemy := _put(BOAR, SPOT + 60.0) as Boar
		enemy.set_physics_process(true)
		player.hurtbox.active = false
		if how == "karsilaninca":
			enemy.parried(player, player.parry.settings)
		else:
			await _until(func() -> bool: return enemy.state == Boar.State.RUN)
			if how == "duvara carpinca":
				enemy._crash()
		var result := await _follow(enemy, [Boar.State.PANT, Boar.State.STAGGER], func() -> bool: return enemy._cooldown > 0.0 and enemy.state in [Boar.State.IDLE, Boar.State.BACK])
		var wanted: float = {"durunca": 1.1, "duvara carpinca": 1.6, "karsilaninca": 1.9}[how]
		_check("domuz %s: %.1f sn kizarir" % [how, wanted], result[1] == 0 and absf(result[0] - wanted) < 0.035, "%.3f sn, uymayan kare %d" % [result[0], result[1]])
	player.hurtbox.active = true


func _combo_on(path: String, open: bool, broken: bool = false) -> void:
	await _fresh()
	var enemy := _put(path, SPOT + 26.0)
	if open:
		_open_up(enemy)
	if broken:
		enemy.set("_iron_broken", true)
	for i in 3:
		await _strike_once()
		player.global_position.x = SPOT
		enemy.global_position.x = SPOT + 26.0
		if open:
			_open_up(enemy)
		await _frames(1)


func _check_damage() -> void:
	var usual: Array[float] = []
	for mode: int in [NONE, ANVIL]:
		label.choose(mode)
		for open: bool in [false, true]:
			await _combo_on(KORMOS, open)
			var strong := mode == ANVIL and open
			_check("%s, dusman %s: kombo %s" % ["Ors" if mode else "Totem'siz", "acik" if open else "kapali", "2+2+2" if strong else "1+1+2"], damages == (([2, 2, 2] if strong else [1, 1, 2]) as Array[int]), damages)
			_check("  son vurus hissi %s" % ("ucunde de" if strong else "yalniz ucuncude"), felt == (([true, true, true] if strong else [false, false, true]) as Array[bool]), felt)
			if usual.is_empty():
				usual = knocks.duplicate()
			_check("  itme ayni", knocks == usual, knocks)
	var sparks := (slots.effect_of(label.totems[1]) as Anvil)._sparks
	await _fresh()
	var enemy := _put(KORMOS, SPOT + 26.0)
	await _strike_once()
	var plain := sparks.is_playing()
	_open_up(enemy)
	await _strike_once()
	_check("kivilcim yalniz aciktaki dusmandan", not plain and sparks.is_playing())
	for open: bool in [false, true]:
		await _fresh()
		enemy = _put(KORMOS, SPOT + 26.0)
		if open:
			_open_up(enemy)
		player.combat.start_heavy(1.0)
		player.state = Player.State.ATTACK
		await _idle()
		_check("agir vurus %s dusmanda 3" % ("acik" if open else "kapali"), damages == ([3] as Array[int]), damages)
	await _combo_on(BOAR, true, true)
	_check("demiri kirik acik domuz: hasar 9", 999 - targets[0].hp == 9, 999 - targets[0].hp)


func _check_fire() -> void:
	var fire := room.get_node("Damga") as DamgaSlots
	var damgas := (fire.get_node("Layer/Switch") as DamgaSwitch).damgas
	for case: Array in [[ANVIL, true, 1, true], [ANVIL, false, 1, false], [NONE, true, 1, false], [ANVIL, true, 0, false]]:
		label.choose(case[0])
		fire.equip(damgas[case[2]])
		await _fresh()
		var enemy := _put(KORMOS, SPOT + 26.0)
		if case[1]:
			_open_up(enemy)
		await _strike_once()
		_check("%s, dusman %s, %s atesi: ilk vurus %s" % ["Ors" if case[0] else "Totem'siz", "acik" if case[1] else "kapali", "kombo" if case[2] else "yalniz dash", "tutusturur" if case[3] else "tutusturmaz"], enemy.has_node(EnemyBurn.NODE_NAME) == case[3])
		fire.unequip(damgas[case[2]].slot)


## Gerçek canlı, gerçekten karşılanmış düşman: üç vuruşta biter mi
func _check_kills() -> void:
	for case: Array in [[KORMOS, 6, "Kormos"], [BOAR, 8, "domuz"]]:
		for mode: int in [NONE, ANVIL]:
			label.choose(mode)
			await _fresh()
			var enemy := _put(case[0], SPOT + 34.0, case[1])
			enemy.set_physics_process(true)
			if enemy is Kormos:
				await _until(func() -> bool: return enemy.get("state") == Kormos.State.HOLD and enemy.get("_timer") < 0.06)
			else:
				enemy.global_position.x = SPOT + 150.0
				await _until(func() -> bool: return enemy.get("state") == Boar.State.RUN and enemy.global_position.x - player.global_position.x <= 62.0)
			await _tap(&"parry")
			await _until(func() -> bool: return player.parry.frozen)
			await _until(func() -> bool: return not player.parry.frozen)
			for i in 3:
				if not is_instance_valid(enemy) or enemy.dead:
					break
				await _strike_once()
			var died := not is_instance_valid(enemy) or enemy.dead
			_check("karsilanan %s tam komboda %s (%s)" % [case[2], "olur" if mode else "olmez", "Ors" if mode else "Totem'siz"], died == (mode == ANVIL), damages)
			if is_instance_valid(enemy) and enemy.dead:
				await _frames(1)
				_check("  olunce kizarma biter", not _glows(enemy))


func _check_glow_ends() -> void:
	label.choose(ANVIL)
	await _fresh()
	var enemy := _put(KORMOS, SPOT + 60.0)
	await _frames(2)
	_check("kapali dusman kizarmaz", not _glows(enemy))
	_open_up(enemy)
	await _frames(2)
	var on := _glows(enemy)
	label.choose(NONE)
	await _frames(2)
	_check("Totem cikinca kizarma kalkar, iz kalmaz", on and not _glows(enemy) and enemy.find_children("*", "HotBody", true, false).is_empty() and _coats(enemy) == 0, _coats(enemy))
	label.choose(ANVIL)
	await _frames(2)
	_check("yeniden takilinca acik dusman yine kizarir", _glows(enemy))
	label.choose(NONE)
	await _frames(2)


func _coats(enemy: Enemy) -> int:
	return enemy.find_children("*", "Node2D", true, false).filter(func(node: Node) -> bool: return node is HotBody.Coat).size()


# ---------------- İkisi, ana oyun ----------------

func _check_both() -> void:
	label.choose(BOTH)
	await _fresh()
	var enemy := _put(KORMOS, SPOT + 26.0)
	_open_up(enemy)
	player.dash._cooldown_timer = 5.0
	await _strike_once()
	_check("ikisi birden: vurus 2 hasar verir ve dash'i doldurur", damages == ([2] as Array[int]) and player.dash.is_full(), damages)
	label.choose(NONE)


func _check_absent() -> void:
	var world := (load(GAME) as PackedScene).instantiate()
	_check("ana oyunda Totem yuvasi yok", world.find_children("*", "TotemSlots", true, false).is_empty())
	world.free()
	_check("eski Totem'ler takili degil, sayilari ayni", Loadout.equipped.all(func(id: StringName) -> bool: return id == &"") and Loadout.CATALOG.totems.size() == 6, Loadout.CATALOG.totems.size())
