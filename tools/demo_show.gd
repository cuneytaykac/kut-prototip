extends "res://tools/demo_chain.gd"
## Kullanıcıya gösterilen sesli kayıtlar (test odası, oyunun kılıç sesleri, Damga kapalı, deneme yazıları gizli). Tek film, iki hâl art arda.
## `-- yel`: aynı dövüş Totem'siz ve Yel Adımı ile. `-- ors`: aynı Körmös Totem'siz ve Örs ile. `-- nefes`: Körmös'ün boşta duruşu.
## Oyuncu insan gibi gecikir, düşmanların canı ve hasarlar oyundaki gibidir. Çalıştırma koşulu demo_gameplay.gd ile aynı.

const FIGHT_ZOOM := 1.5                          ## Dövüş kayıtlarında kamera yakın: telefonda okunsun (oyunda 1)
const LONGEST := 12.0                            ## Dövüş bundan uzarsa kesilir (sn)

var _title := Label.new()
var _note := Label.new()
var _strikes := 0
var _dashes := 0
var _refused := 0                                ## Dolmamışken basılan dash
var _wait_from := -1
var _waits: Array[float] = []                    ## Dash istenince çıkmasına kadar geçen süre
var _began := 0
var _seed := 10                                  ## `tohum=8`: insan gecikmeleri değişir
var _foe: Enemy                                  ## Örs: vuruşu sayılan düşman


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	for arg: String in args:
		if arg.begins_with("tohum="):
			_seed = int(arg.trim_prefix("tohum="))
	seed(_seed)
	_room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in _room.get_children():
		if node is Enemy or node is TrainingDummy:
			_room.remove_child(node)
			node.free()
	player = _room.get_node("Player") as Player
	player.position = Vector2(START, FLOOR)
	add_child(_room)
	Events.player_health_changed.connect(_on_health_changed)
	_hide_trial_labels()
	_add_text(_title, 14.0, 18)
	_add_text(_note, 38.0, 11)
	player.combat.hit_landed.connect(_on_strike_landed)
	player.dash.started.connect(_on_dash)
	player.dash.double_tap_dash = false          # yön tuşuna sık basış dash sayılmasın
	if "nefes" in args:
		await _breath()
	else:
		player.get_viewport().get_camera_2d().zoom = Vector2.ONE * FIGHT_ZOOM
		var totem: int = 1 if "yel" in args else 2
		for mode: int in [0, totem]:
			(_room.get_node("Totem/Layer/Switch") as TotemSwitch).choose(mode)
			_title.text = ["TOTEM YOK", "YEL ADIMI", "ÖRS"][mode]
			await _begin()
			if totem == 1:
				await _wind_fight()
			else:
				await _anvil_fight()
			await _end()
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


func _hide_trial_labels() -> void:
	for path: String in ["HUDLayer/ParryFeel", "HUDLayer/EnemySwitch", "HUDLayer/ChainSwitch", "HUDLayer/HoldSwitch", "Damga/Layer", "Totem/Layer", "HUDLayer/SwordSoundSwitch"]:
		_room.get_node(path).set("visible", false)


func _add_text(label: Label, top: float, font_size: int) -> void:
	label.position = Vector2(0.0, top)
	label.size = Vector2(480.0, 20.0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.05, 0.08))
	label.add_theme_constant_override(&"outline_size", 4)
	_room.get_node("HUDLayer").add_child(label)


func _process(delta: float) -> void:
	super(delta)
	if _wait_from >= 0 and not _foe and _elapsed - _wait_from > 3:
		_note.text = "dash dolmadı, bekliyor"


## Her hâl aynı yerden, tam canla başlar
func _begin() -> void:
	_release_all()
	for enemy: Node in _alive():
		enemy.free()
	player.health.fill()
	player.place_at(Vector2(START, FLOOR))
	player.facing = 1.0
	player.dash.refill()
	_strikes = 0
	_dashes = 0
	_refused = 0
	_wait_from = -1
	_waits.clear()
	_hurts = 0
	_note.text = ""
	seed(_seed)
	await _wait(0.4)
	_began = _elapsed
	print("BASLA %s %.2f" % [_title.text, _elapsed / float(FPS)])


func _end() -> void:
	_release_all()
	var took := (_elapsed - _began) / float(FPS)
	print("BITTI %s %.2f sn: dovus %.2f sn, vurus %d, dash %d, bosa dash basisi %d, bekleme %s, darbe %d" % [_title.text, _elapsed / float(FPS),
			(_elapsed - _began) / float(FPS), _strikes, _dashes, _refused, _waits.map(func(w: float) -> float: return snappedf(w, 0.01)), _hurts])
	await _wait(0.3)                             # ses kuyruğu bitsin, sonra sonuç okunurken görüntü durur
	if _foe == null:
		_note.text = ("iki düşman %.1f saniyede düştü" % took).replace(".", ",")
	_room.process_mode = Node.PROCESS_MODE_DISABLED
	await _wait(0.8)
	_room.process_mode = Node.PROCESS_MODE_INHERIT


func _on_strike_landed(_step: AttackStep) -> void:
	if player.combat.is_first_target():
		_strikes += 1
	if _foe:
		_note.text = "%d vuruşta düştü" % _strikes if _foe.dead else "%d. vuruş" % _strikes
	print("  %.2f vurus %d hasar %d%s" % [_elapsed / float(FPS), _strikes, player.combat.last_hit.damage, "" if player.is_on_floor() else " (havada)"])


func _on_dash() -> void:
	_dashes += 1
	print("  %.2f dash%s" % [_elapsed / float(FPS), "" if player.is_on_floor() else " (havada)"])


func _alive() -> Array[Node]:
	return _room.get_children().filter(func(node: Node) -> bool: return node is Enemy and not (node as Enemy).dead)


func _nearest() -> Enemy:
	var near: Enemy = null
	for enemy: Enemy in _alive():
		if near == null or absf(_gap(enemy)) < absf(_gap(near)):
			near = enemy
	return near


func _gap(enemy: Enemy) -> float:
	return enemy.global_position.x - player.global_position.x


func _side(direction: float) -> StringName:
	return &"move_right" if direction > 0.0 else &"move_left"


## İnsan gecikmesi
func _react(least: float = 0.03, most: float = 0.09) -> void:
	await _wait(randf_range(least, most))


## Kaçmak ister: dash çıkana dek yürür, tuşa yeniden yeniden basar
func _dash_when_ready(direction: float) -> void:
	_release_all()
	_press(_side(direction))
	var asked := _elapsed
	var before := _dashes
	while _dashes == before:
		if not player.dash.is_full():
			_refused += 1
			if _wait_from < 0:
				_wait_from = _elapsed
		_press(&"dash")
		for i in 5:
			if _dashes == before:
				await _frames(1)
		_release(&"dash")
		for i in 3:
			if _dashes == before:
				await _frames(1)
	_waits.append((_elapsed - asked) / float(FPS))
	_wait_from = -1
	_note.text = ""


## Dash sürerken geri döner ve vurur; dash biter bitmez kılıç iner
func _turn_and_strike(enemy: Enemy) -> void:
	await _frames(randi_range(3, 5))
	_release_all()
	if is_instance_valid(enemy):
		_press(_side(_gap(enemy)) if absf(_gap(enemy)) > 4.0 else _side(-player.dash.direction))
	await _frames(2)
	var before := _strikes
	await _tap(&"attack")
	await _until(func() -> bool: return player.state != Player.State.DASH)
	for i in 16:
		if _strikes > before or not (player.combat.is_attacking() or player.combat.wants_attack()):
			break
		await _frames(1)
	_release_all()


func _wind_fight() -> void:
	_place(_room, "res://scenes/kormos.tscn", START + 140.0)
	_place(_room, "res://scenes/kormos.tscn", START + 178.0)
	var first := _nearest()
	await _wait(0.25)
	_press(&"move_right")
	await _until(func() -> bool: return _gap(first) < 70.0)
	_press(&"jump")                              # havada: üstünden dash, dönüp vuruş, yeniden dash
	await _wait(0.2)
	await _dash_when_ready(1.0)
	await _turn_and_strike(first)
	await _react()
	await _dash_when_ready(-1.0)
	await _until(player.is_on_floor)
	_release_all()
	await _react(0.05, 0.12)
	while _alive() and _elapsed - _began < LONGEST * FPS:
		var enemy := _nearest()
		if absf(_gap(enemy)) > 62.0:
			_press(_side(_gap(enemy)))
			await _until(func() -> bool: return absf(_gap(enemy)) < 48.0)
		await _dash_when_ready(signf(_gap(enemy)))
		await _turn_and_strike(enemy)
		await _react()
	_release_all()


## Baltanın altından geçer, saplanan baltanın arkasında komboya girer; düşman düşene kadar vurur
func _anvil_fight() -> void:
	var enemy := _place(_room, "res://scenes/kormos.tscn", START + 135.0) as Kormos
	_foe = enemy
	await _wait(0.3)
	_press(&"move_right")
	await _wait(0.25)
	_release(&"move_right")
	await _until(func() -> bool: return enemy.state == Kormos.State.HOLD)
	await _wait(0.05)
	await _dash_when_ready(1.0)
	await _until(func() -> bool: return player.state != Player.State.DASH)
	_release_all()
	_press(&"move_left")                         # döner, saplı baltayı görür, yanına varınca vurur
	await _until(func() -> bool: return absf(_gap(enemy)) <= 27.0)
	_release_all()
	await _strike()
	while not enemy.dead and _elapsed - _began < 8 * FPS:
		await _strike_done()
		if enemy.dead:
			break
		if absf(_gap(enemy)) > 27.0:
			_press(_side(_gap(enemy)))
			await _until(func() -> bool: return absf(_gap(enemy)) <= 25.0)
			_release_all()
		await _strike()
	print("  dustu: vurus %d, can %d" % [_strikes, enemy.hp])


func _strike_done() -> void:
	await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())


func _breath() -> void:
	var enemy := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	enemy.position = Vector2(START + 175.0, FLOOR)
	_room.add_child(enemy)
	var breath: float = enemy.visual.idle_clip.length()
	enemy.state_changed.connect(func(state: Kormos.State) -> void: print("  %.2f kormos %s" % [_elapsed / float(FPS), Kormos.State.keys()[state]]))
	_title.text = "OYUNDAKİ BOY"
	await _until(func() -> bool: return enemy.visual._idle_time >= breath * 1.5)
	print("  %.2f buyutme, bir nefes %.2f sn" % [_elapsed / float(FPS), breath])
	_title.text = "BÜYÜTÜLMÜŞ (yalnız kayıtta)"
	var near := Camera2D.new()
	near.zoom = Vector2(4.0, 4.0)
	near.position = Vector2(enemy.position.x, FLOOR - 25.0)
	_room.add_child(near)
	near.make_current()
	await _until(func() -> bool: return enemy.visual._idle_time >= breath * 4.7)
	print("  %.2f cirak yaklasir" % (_elapsed / float(FPS)))
	_title.text = "ÇIRAK YAKLAŞIYOR"
	near.zoom = Vector2(2.4, 2.4)
	near.position = Vector2(enemy.position.x - 80.0, FLOOR - 28.0)
	await _wait(0.8)
	_press(&"move_right")
	await _until(func() -> bool: return enemy.state == Kormos.State.WALK)
	await _wait(0.15)
	_release_all()
	await _wait(1.3)
