extends SceneTree
## Isı denemesinin başsız denetimi: sahneyi açar, tuşlara basar, kuralları sayar. Hissi ÖLÇMEZ.
## godot --headless --fixed-fps 60 --path . --script res://tools/trial/check_heat_trial.gd

const SCENE := "res://scenes/trial/heat_trial.tscn"
const FLOOR_Y := 238.0

var trial: HeatTrial
var player: TrialPlayer
var config: HeatTrialConfig
var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(7)
	await _check_parity()
	await _check_movement()
	await _check_combo()
	await _check_kormos_attack()
	await _check_heat()
	await _check_flow()
	await _check_defence()
	await _check_white()
	await _check_quench()
	await _check_three()
	await _check_keys()
	print("\nSONUC: %d gecti, %d kaldi" % [_passed, _failed])
	trial.queue_free()
	await _frames(5)
	quit(1 if _failed > 0 else 0)


# ---------------- Yardımcılar ----------------

func _check(label: String, ok: bool, detail: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("%s  %s  %s" % ["ok   " if ok else "KALDI", label, detail])


func _near(a: float, b: float, tolerance: float) -> bool:
	return absf(a - b) <= tolerance


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


## Koşul sağlanana kadar bekler; sınır aşılırsa false
func _until(condition: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if condition.call():
			return true
		await physics_frame
	return condition.call()


func _tap(action: StringName, held_frames: int = 3) -> void:
	Input.action_press(action)
	await _frames(held_frames)
	Input.action_release(action)


## Temiz sahne. Ayarların kopyası kullanılır; sınamada değişen değer ürüne sızmaz
func _open(count: int) -> void:
	for action: StringName in [&"move_left", &"move_right", &"jump", &"dash", &"attack"]:
		if InputMap.has_action(action):
			Input.action_release(action)
	if trial:
		trial.queue_free()
		await process_frame
	Engine.time_scale = 1.0
	trial = (load(SCENE) as PackedScene).instantiate() as HeatTrial
	config = (load("res://scenes/trial/heat_trial_config.tres") as HeatTrialConfig).duplicate(true) as HeatTrialConfig
	trial.config = config
	player = trial.get_node("Player") as TrialPlayer
	player.config = config
	var spawner := trial.get_node("Spawner") as TrialSpawner
	spawner.config = config
	spawner.target_count = count
	root.add_child(trial)
	await _frames(4)


## Yerinde duran, saldırmayan hedef
func _dummy(distance: float) -> TrialKormos:
	config.kormos_patrol_speed = 0.0
	config.kormos_max_hp = 999
	config.kormos_knockback_mult = 0.0
	trial.spawner.restart(1)
	var k := trial.spawner.alive()[0]
	k.attack_permit = func() -> bool: return false
	k.global_position = Vector2(player.global_position.x + distance, FLOOR_Y)
	await _frames(3)
	return k


func _idle() -> bool:
	return player.state == TrialPlayer.State.MOVE


# ---------------- 1. adım ----------------

func _check_parity() -> void:
	await _open(0)
	var move := PlayerMovement.new()
	for key: String in ["max_speed", "ground_accel", "ground_decel", "air_accel", "air_decel", "jump_height",
			"time_to_apex", "fall_gravity_mult", "jump_cut_mult", "max_fall_speed", "coyote_time", "jump_buffer_time"]:
		if config.get(key) != move.get(key):
			_check("yurume degeri ayni: " + key, false, [config.get(key), move.get(key)])
	var original_dash := PlayerDash.new()
	for key: String in ["dash_distance", "dash_duration", "dash_cooldown", "dash_buffer_time", "dash_end_speed_mult",
			"double_tap_dash", "double_tap_window", "afterimage_interval"]:
		if config.get(key) != original_dash.get(key):
			_check("atilma degeri ayni: " + key, false, [config.get(key), original_dash.get(key)])
	var original := load("res://data/player_combo.tres") as AttackCombo
	for i in 3:
		for key: String in ["startup", "active", "recovery", "damage", "hitbox_size", "hitbox_offset", "lunge", "knockback"]:
			if config.combo[i].get(key) != original.steps[i].get(key):
				_check("kombo %d ayni: %s" % [i + 1, key], false, [config.combo[i].get(key), original.steps[i].get(key)])
	_check("yurume, atilma ve kombo sayilari bugunku oyuncuyla karsilastirildi", _failed == 0)
	move.free()
	original_dash.free()


func _check_movement() -> void:
	await _open(0)
	Input.action_press(&"move_right")
	await _frames(20)
	_check("yurume hizi 130", _near(player.velocity.x, 130.0, 0.5), player.velocity.x)
	Input.action_release(&"move_right")
	await _frames(10)
	player.global_position.x = 360.0
	var top := player.global_position.y
	Input.action_press(&"jump")
	for i in 40:
		await physics_frame
		top = minf(top, player.global_position.y)
	Input.action_release(&"jump")
	_check("ziplama yuksekligi ~48", _near(FLOOR_Y - top, 48.0, 4.0), FLOOR_Y - top)
	await _until(func() -> bool: return player.is_on_floor(), 60)
	var from := player.global_position.x
	_tap(&"dash")
	await _until(func() -> bool: return player.state == TrialPlayer.State.DASH, 5)
	await _until(_idle, 30)
	_check("atilma ~72 px", _near(player.global_position.x - from, 75.0, 10.0), player.global_position.x - from)


func _check_combo() -> void:
	await _open(1)
	var k := await _dummy(26.0)
	var damages: Array[int] = []
	for i in 3:
		var before := k.hp
		await _tap(&"attack")
		await _until(func() -> bool: return k.hp < before, 40)
		damages.append(before - k.hp)
		await _until(_idle, 60)
	_check("kombo hasari 1, 1, 2", damages == ([1, 1, 2] as Array[int]), damages)
	await _frames(30)
	k = await _dummy(26.0)
	var start := k.hp
	Input.action_press(&"attack")
	await _until(func() -> bool: return k.hp < start, 20)
	var first := start - k.hp
	await _until(func() -> bool: return k.hp < start - first, 60)
	_check("basili tut: once 1, sonra agir 3", first == 1 and start - k.hp == 4, start - k.hp)
	await _frames(90)
	_check("basili tutmak tek agir vurus verir", start - k.hp == 4, start - k.hp)
	Input.action_release(&"attack")


func _check_kormos_attack() -> void:
	await _open(1)
	config.hurt_iframes = 0.0   # dokunulmazlık çoklu hasarı gizlemesin
	var k := trial.spawner.alive()[0]
	k.global_position = Vector2(player.global_position.x + 90.0, FLOOR_Y)
	player._iframe_timer = 0.0
	var signalled := await _until(func() -> bool: return k.state == TrialKormos.State.TELEGRAPH, 120)
	_check("kormos saldiridan once isaret verir", signalled)
	await _until(func() -> bool: return k.state == TrialKormos.State.RECOVER, 120)
	_check("tek atilma bir kez hasar sayar", player.hp == config.player_max_hp - 1, player.hp)
	k._on_hit_received(TrialHit.create(99, 1.0, 0.0))
	_check("olen kormos listeden duser", trial.spawner.alive().is_empty())
	var back := await _until(func() -> bool: return trial.spawner.alive().size() == 1, 120)
	_check("kormos yeniden dogar", back)


# ---------------- 2. adım ----------------

func _check_heat() -> void:
	await _open(1)
	var heat := player.heat
	var audio := player.audio
	var k := await _dummy(26.0)
	for i in 3:
		await _tap(&"attack")
		await _until(_idle, 80)
	var combo_heat := config.combo[0].heat + config.combo[1].heat + config.combo[2].heat
	_check("bir komboda vuruslarin isisi toplanir", _near(heat.value, combo_heat, 0.01), heat.value)
	_check("soguk vurus sesi 3 kez", audio.play_count[&"hit_cold"] == 3, audio.play_count[&"hit_cold"])
	heat._set_value(22.0)
	_check("22 isida yalniz uc kizarir", player.sword.color_at(0.97) != TrialSwordView.COLD_COLOR
			and player.sword.color_at(0.3) == TrialSwordView.COLD_COLOR)
	heat._set_value(39.9)
	_check("39,9 isi hala soguk", heat.stage == TrialHeat.Stage.COLD)
	heat._set_value(42.0)
	_check("42 isi kizil", heat.stage == TrialHeat.Stage.RED)
	await _tap(&"attack")
	await _until(_idle, 80)
	_check("kizil vurus sesi", audio.play_count[&"hit_red"] == 1)
	var before := heat.value
	await _frames(int(60 * (config.idle_delay - 0.5)))
	_check("soguma baslangicindan once sogumaz", heat.value == before, [config.idle_delay, heat.value])
	await _until(func() -> bool: return heat.value < before, 60)
	before = heat.value
	await _frames(60)
	_check("sonra saniyede 12 sogur", _near(before - heat.value, 12.0, 0.5), before - heat.value)
	heat.value = 60.0
	heat.on_hurt()
	_check("darbe 30 goturur", _near(heat.value, 30.0, 0.01), heat.value)
	heat._set_value(99.0)
	await _tap(&"attack")
	await _until(func() -> bool: return heat.is_white(), 40)
	_check("100'de akkor", heat.is_white(), heat.white_left)
	_check("akkor girisinde oyun donar", Engine.time_scale == 0.0)
	_check("koruk sesi", audio.play_count[&"bellows"] == 1)
	_check("akkorda kilic beyaz", player.sword.color_at(0.1) == TrialSwordView.WHITE_COLOR)
	await _until(_idle, 80)
	var hp := k.hp
	var left := heat.white_left
	await _tap(&"attack")
	await _until(_idle, 80)
	_check("akkorda isabet sureyi uzatmaz", heat.white_left < left, heat.white_left)
	_check("akkor vurus sesi", audio.play_count[&"hit_white"] == 1)
	_check("akkorda ikinci vurus 1+1", hp - k.hp == 2, hp - k.hp)
	await _until(func() -> bool: return heat.is_warning(), 400)
	_check("son 1,5 sn titresim ve uyari sesi", audio.play_count[&"warning"] == 1 and _near(heat.white_left, 1.5, 0.05), heat.white_left)
	await _until(func() -> bool: return not heat.is_white(), 200)
	_check("akkor bitince isi 0, kararma sesi", heat.value == 0.0 and audio.play_count[&"darken"] == 1, heat.value)


# ---------------- Akıcılık ----------------

## Önden (-1) ya da arkadan (1) tek bir ısırık
func _bite(direction: float) -> TrialHit:
	player._iframe_timer = 0.0
	var hit := TrialHit.create(1, direction, 0.0)
	player.hurtbox.receive(hit)
	return hit


## Kombonun üçüncü (en ağır) vuruşunu başlatır
func _start_third_strike() -> void:
	player.combat._index = 2
	player.combat._grace_timer = 1.0
	Input.action_press(&"attack")
	await _until(func() -> bool: return player.combat.is_striking(), 5)
	Input.action_release(&"attack")


func _check_flow() -> void:
	await _open(0)
	for phase: TrialCombat.Phase in [TrialCombat.Phase.STARTUP, TrialCombat.Phase.ACTIVE, TrialCombat.Phase.RECOVERY]:
		await _start_third_strike()
		await _until(func() -> bool: return player.combat.phase == phase, 60)
		Input.action_press(&"dash")
		await _frames(3)
		_check("atilma vurusu keser: " + TrialCombat.Phase.keys()[phase], player.state == TrialPlayer.State.DASH)
		Input.action_release(&"dash")
		await _frames(60)
	player.global_position.x = 360.0
	_tap(&"dash")
	await _until(func() -> bool: return player.state == TrialPlayer.State.DASH, 5)
	_tap(&"attack")
	await _until(func() -> bool: return player.state != TrialPlayer.State.DASH, 30)
	await _frames(2)
	_check("atilirken basilan vurus atilma biter bitmez cikar", player.combat.is_striking())
	await _frames(40)
	await _start_third_strike()
	_tap(&"jump", 20)
	await _until(func() -> bool: return player.combat.in_recovery(), 30)
	await _frames(3)
	_check("vurusun basinda basilan ziplama unutulmaz", player.velocity.y < 0.0, player.velocity.y)
	await _frames(60)
	await _start_third_strike()
	_tap(&"jump", 20)
	await _until(func() -> bool: return player.combat.phase == TrialCombat.Phase.ACTIVE, 30)
	_tap(&"attack")
	await _until(func() -> bool: return not player.combat.is_striking() or player.velocity.y < 0.0, 30)
	_check("bekleyen ziplama vurus toparlanmasini bedavaya kesmez", player.velocity.y < 0.0, player.velocity.y)
	await _frames(60)
	player.global_position.x = 360.0
	await _start_third_strike()
	await _until(func() -> bool: return player.combat.in_recovery(), 30)
	Input.action_press(&"move_right")
	await _frames(8)
	_check("toparlanirken yurunur", player.combat.in_recovery() and _near(player.velocity.x, 130.0, 0.5), player.velocity.x)
	Input.action_release(&"move_right")


func _check_defence() -> void:
	await _open(0)
	_check("kalkan tusu yok", not InputMap.has_action(&"shield"))
	Input.action_press(&"dash")
	await _until(func() -> bool: return player.state == TrialPlayer.State.DASH, 5)
	var hit := _bite(-1.0)
	_check("atilirken darbe bosa gider, isi vermez", not hit.landed and player.heat.value == 0.0, player.heat.value)
	Input.action_release(&"dash")
	await _until(_idle, 30)
	_check("onden gelen darbe gecer", _bite(-1.0).landed and player.hp == config.player_max_hp - 1, player.hp)


# ---------------- 4. adım ----------------

func _make_white() -> void:
	player.heat.add(config.heat_max)
	await _until(func() -> bool: return Engine.time_scale > 0.0, 60)


func _check_white() -> void:
	await _open(1)
	var k := await _dummy(40.0)
	await _tap(&"dash")
	await _until(_idle, 30)
	_check("sogukken atilma kesmez", k.hp == 999, k.hp)
	await _frames(40)
	k.global_position.x = player.global_position.x + 40.0
	await _make_white()
	await _tap(&"dash")
	await _until(func() -> bool: return k.hp < 999, 30)
	await _until(_idle, 60)
	_check("akkorken atilma bir kez 1 hasar keser", k.hp == 998, k.hp)
	var left := player.heat.white_left
	player.heat.on_hurt()
	_check("akkorken darbe 2 sn goturur", _near(left - player.heat.white_left, 2.0, 0.001))


## Vuruşu basılı tutup su verir; verilen hasarı döndürür (ilk vuruşunki hariç)
func _hold_quench(k: TrialKormos) -> int:
	Input.action_press(&"attack")
	await _until(func() -> bool: return player.combat.kind == TrialCombat.Kind.QUENCH and player.combat.is_striking(), 120)
	var before := k.hp
	await _until(func() -> bool: return k.hp < before, 60)
	Input.action_release(&"attack")
	return before - k.hp


func _check_quench() -> void:
	await _open(1)
	var k := await _dummy(26.0)
	var heat := player.heat
	await _make_white()
	var early := await _hold_quench(k)
	_check("erken su verme 3+5", early == 8, early)
	_check("su verince isi 40, kizil", _near(heat.value, 40.0, 0.5) and heat.stage == TrialHeat.Stage.RED, heat.value)
	_check("buhar sesi, kararma sesi degil", player.audio.play_count[&"steam"] == 1 and player.audio.play_count[&"darken"] == 0)
	_check("ekran agarir", player.fx.screen.visible)
	await _until(_idle, 90)
	_check("agarma soner", not player.fx.screen.visible)
	await _make_white()
	heat.white_left = 0.45
	var late := await _hold_quench(k)
	_check("son anda su verme 3", late == 3, late)
	await _until(_idle, 90)

	# Akkordan önce basılı tutulan tuş su vermemeli
	await _open(1)
	k = await _dummy(26.0)
	player.heat.value = 96.0
	Input.action_press(&"attack")
	await _until(func() -> bool: return player.combat.kind == TrialCombat.Kind.HEAVY, 120)
	await _until(_idle, 90)
	Input.action_release(&"attack")
	_check("akkora girerken basili tus agir vurur, isiyi bosaltmaz", player.heat.is_white() and player.audio.play_count[&"steam"] == 0)


# ---------------- 5. adım ----------------

func _check_three() -> void:
	await _open(1)
	trial._restart(3)
	await _frames(3)
	config.kormos_sight = Vector2(2000, 200)   # üçü de görsün ki sınır gerçekten sınansın
	config.player_max_hp = 99
	player.hp = 99
	var spawner := trial.spawner
	_check("uc kormos", spawner.alive().size() == 3, spawner.alive().size())
	var most := 0
	for i in 900:
		var attackers := 0
		for k: TrialKormos in spawner.alive():
			if k.is_attacking():
				attackers += 1
		most = maxi(most, attackers)
		await physics_frame
	_check("ayni anda en cok 2 saldirgan", most == 2, most)
	config.player_max_hp = 5
	player.heat.add(50.0)
	player.state = TrialPlayer.State.MOVE
	player._iframe_timer = 0.0
	player.hp = 1
	_bite(1.0)
	_check("can bitince olur", player.state == TrialPlayer.State.DEAD)
	await _until(_idle, 90)
	_check("yeniden dogar: can dolu, silah soguk", player.hp == 5 and player.heat.value == 0.0, [player.hp, player.heat.value])


## Gerçek tuş olayları: eylem adları değil, klavyenin kendisi
func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await _frames(2)


func _check_keys() -> void:
	await _open(1)
	await _key(KEY_J, true)
	_check("J vurur", player.combat.is_striking())
	await _key(KEY_J, false)
	await _key(KEY_3, true)
	_check("3 uc kormos getirir", trial.spawner.alive().size() == 3)
	var help := trial.get_node("Overlay/Help") as Label
	var debug := trial.get_node("Overlay/Debug") as Label
	_check("yardim acik, hata ayiklama kapali baslar", help.visible and not debug.visible)
	await _key(KEY_H, true)
	await _key(KEY_F1, true)
	_check("H yardimi kapatir, F1 sayilari acar", not help.visible and debug.visible)
