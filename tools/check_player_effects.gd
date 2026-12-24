extends Node
## Oyuncu efektlerinin denetimi ve önizlemesi (pencere açmaz).
## godot --headless --fixed-fps 60 --path . res://tools/check_player_effects.tscn [-- önizleme.png dash_önizleme.png hava_önizleme.png ağır_önizleme.png tutunma_önizleme.png]
## Başsız kipte ekran çizilmez: önizleme, oyunun o an gösterdiği kare ve efekt piksellerinden birleştirilir.

const Snapshot := preload("res://tools/player_snapshot.gd")
const ROOM := "res://scenes/test_room.tscn"
const PLAYER := "res://scenes/player.tscn"
const HIT_FRAMES: Array[int] = [2, 3, 2]
const NEXT_RATIOS: Array[float] = [1.0, 0.6, 1.0] ## İsabetten sonraki karede namlu yolun neresinde (2. vuruşta iz namlunun önünden gider)
const ZOOM := 8                                  ## Önizlemede bir dünya birimi kaç piksel
const VIEW := Rect2(-34, -54, 76, 60)            ## Yere son basılan noktaya göre görünen alan (birim)
const DASH_VIEW := Rect2(-46, -46, 144, 54)      ## Dash'in başladığı noktaya göre
const AIR_VIEW := Rect2(-44, -106, 88, 114)      ## Havadaki vuruşların altındaki zemine göre
const AIR_ARC := PlayerEffects.AIR_ARC
const CLIMB_VIEW := Rect2(-44, -42, 88, 96)       ## Tutunulan köşeye göre
const HEAVY_ARC := PlayerEffects.HEAVY_ARC

## Karenin sonunda haber verir (animatör, görsel ve efektler işledikten sonra)
class Late extends Node:
	signal done
	func _process(_delta: float) -> void:
		done.emit()

var player: Player
var effects: PlayerEffects
var room: Node
var late := Late.new()
var panels: Array[Image] = []
var dash_panels: Array[Image] = []
var air_panels: Array[Image] = []
var heavy_panels: Array[Image] = []
var climb_panels: Array[Image] = []
var failed := 0
var passed := 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(7)
	get_tree().root.size = Vector2i(1920, 1080)  # 4 kat: ince piksel önizlemede tam sayı eder
	late.process_priority = 1000
	get_tree().root.add_child(late)
	await _open()
	_check_arcs()
	await _check_combo()
	await _check_left_and_layers()
	await _check_dust()
	await _check_dash()
	await _check_air_attack()
	await _check_plunge()
	await _check_plunge_exits()
	await _check_heavy()
	await _check_heavy_exits()
	await _check_climb()
	await _check_climb_refusals()
	await _check_thin_ledges()
	await _check_climb_exits()
	await _check_heights()
	await _check_hurt_and_death()
	await _check_missing_clips()
	await _check_gameplay_unchanged()
	await _check_box_player()
	var args := OS.get_cmdline_user_args()
	if args:
		_save_preview(args[0], panels, 4)
		_save_preview(args[1], dash_panels, 2)
		_save_preview(args[2], air_panels, 4)
		_save_preview(args[3], heavy_panels, 4)
		_save_preview(args[4], climb_panels, 5)
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _check(label: String, ok: bool, value: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("%s  %s  %s" % ["ok   " if ok else "KALDI", label, value])


func _open() -> void:
	_release()
	if room:
		room.queue_free()
		await get_tree().process_frame
	Engine.time_scale = 1.0
	room = (load(ROOM) as PackedScene).instantiate()
	room.get_node("Kormos2").free()
	room.get_node("Kormos").free()                     # oyuncuyu kovalar, ölçümü böler; kendi denetimi check_kormos
	get_tree().root.add_child(room)
	player = room.get_node("Player") as Player
	effects = player.get_node("Effects") as PlayerEffects
	await _frames(60)


func _frames(count: int) -> void:
	for i in count:
		await late.done


func _release() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack"]:
		Input.action_release(action)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)


func _until(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await late.done
	return false


func _active() -> bool:
	return player.combat.phase == PlayerCombat.Phase.ACTIVE


# ---------------- Savurma izi ----------------

## Yayın ucu, klipte görünen namlunun ucuna değiyor mu (en çok 1 birim = 8 kaynak pikseli)
func _check_arcs() -> void:
	for i in 3:
		var arc := effects.trail.arcs[i]
		var clip := StringName("attack_%d" % (i + 1))
		_check("yay %d isabet karesinde namlunun ucunda" % (i + 1), _tip_error(clip, HIT_FRAMES[i], arc, arc.head_start) <= 8.0, _tip_error(clip, HIT_FRAMES[i], arc, arc.head_start))
		_check("yay %d sonraki karede de ucunda" % (i + 1), _tip_error(clip, HIT_FRAMES[i] + 1, arc, NEXT_RATIOS[i]) <= 8.0, _tip_error(clip, HIT_FRAMES[i] + 1, arc, NEXT_RATIOS[i]))
	var air := effects.trail.arcs[AIR_ARC]
	_check("hava yayi isabet karesinde namlunun ucunda", _tip_error(&"air_attack", 2, air, air.head_start) <= 8.0, _tip_error(&"air_attack", 2, air, air.head_start))
	_check("hava yayi sonraki karede de ucunda", _tip_error(&"air_attack", 3, air, 1.0) <= 8.0, _tip_error(&"air_attack", 3, air, 1.0))
	var heavy := effects.trail.arcs[HEAVY_ARC]
	_check("agir yay isabet karesinde namlunun ucunda", _tip_error(&"heavy", 2, heavy, 1.0) <= 8.0, _tip_error(&"heavy", 2, heavy, 1.0))
	_check("agir yay hazirligin son karesinden gecer", _tip_error(&"heavy", 1, heavy, 0.25) <= 8.0, _tip_error(&"heavy", 1, heavy, 0.25))
	var second := effects.trail.arcs[1]
	_check("yay 2 toparlanma basinda da ucunda", _tip_error(&"attack_2_rec", 0, second, 0.8) <= 8.0, _tip_error(&"attack_2_rec", 0, second, 0.8))


func _tip_error(clip: StringName, frame: int, arc: SwordTrailArc, ratio: float) -> float:
	var sheet := player.visual.layer_skin(&"blade").sheet_for(clip)
	var image := Snapshot.cell_image(sheet, sheet.region(frame))
	var hilt := arc.hilt_at(ratio)
	var tip := hilt
	for y in image.get_height():
		for x in image.get_width():
			var point := Vector2(sheet.cell.position) + Vector2(x, y)
			if image.get_pixel(x, y).a > 0.5 and point.distance_to(hilt) > tip.distance_to(hilt):
				tip = point
	return tip.distance_to(arc.tip_at(ratio))


func _check_combo() -> void:
	for i in 3:
		_tap(&"attack")
		await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.STARTUP and player.combat._index == i, 40)
		_check("vurus %d hazirlanirken yeni iz yok" % (i + 1), not effects.trail.is_playing())
		_snap()
		await _until(_active, 20)
		_check("iz %d isabet karesiyle ayni anda" % (i + 1), effects.trail._index == i and effects.trail._elapsed == 0.0
				and player.visual.clip.clip_name == StringName("attack_%d" % (i + 1)) and player.visual.frame == HIT_FRAMES[i],
				[player.visual.clip.clip_name, player.visual.frame, effects.trail.pixels().size()])
		_snap()
		var starts := [0]
		var last := effects.trail._elapsed
		var life := 0
		while effects.trail.is_playing() and life < 30:
			await late.done
			life += 1
			starts[0] += int(effects.trail._elapsed < last)
			last = effects.trail._elapsed
			if life in [2, 4]:
				_snap()
		_check("iz %d tek kez baslar, 80-120 ms surer" % (i + 1), starts[0] == 0 and life * 1000.0 / 60.0 >= 80.0 and life * 1000.0 / 60.0 <= 120.0, roundi(life * 1000.0 / 60.0))
	await _frames(60)
	_check("gecici beyaz dikdortgen gorunmez", player.combat.slash.self_modulate.a == 0.0)


func _check_left_and_layers() -> void:
	var before := _strike_pixels.bind(1.0)
	var bare: Dictionary = await before.call()
	for layer: StringName in player.visual.layer_names():
		player.visual.set_layer_visible(layer, false)
	var hidden: Dictionary = await before.call()
	_check("katmanlar gizlenince iz degismez", bare == hidden and not bare.is_empty(), bare.size())
	for layer: StringName in player.visual.layer_names():
		player.visual.set_layer_visible(layer, true)
	effects.trail.color = Color(1.0, 0.35, 0.1)
	var red: Dictionary = await before.call()
	_check("tek renk ayari butun tonlari degistirir", red.keys() == bare.keys() and red.values()[0] != bare.values()[0])
	effects.trail.color = Color(0.74, 0.84, 0.94)
	var left: Dictionary = await _strike_pixels(-1.0)
	_check("sola vurusta iz aynalanir", effects.trail.scale.x == -1.0 and left == bare)


func _strike_pixels(facing: float) -> Dictionary:
	player.facing = facing
	_tap(&"attack")
	await _until(_active, 20)
	var shown := effects.trail.pixels()
	await _frames(60)
	return shown


# ---------------- Toz ----------------

func _grains() -> int:
	return effects.dust._grains.size()


## Koşunun ve kenarın ince tozu (GroundDust)
func _crumbs(young: float = INF) -> int:
	return (player.get_node(^"GroundDust") as GroundDust).crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.age < young).size()


func _total(burst: CrumbBurst) -> int:
	return burst.crumbs + burst.ash


func _check_dust() -> void:
	var rules := (player.get_node(^"GroundDust") as GroundDust).rules
	await _open()
	Input.action_press(&"jump")
	await _until(func() -> bool: return not player.is_on_floor(), 10)
	_check("ziplarken toz", _grains() == effects.jump_dust.count, _grains())
	await _frames(4)
	_snap()
	await _until(player.is_on_floor, 90)
	_check("inerken toz", _grains() == effects.land_dust.count, _grains())
	Input.action_release(&"jump")
	await _frames(4)
	_snap()
	await _frames(30)
	_check("toz kisa omurlu", _grains() == 0, _grains())
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.velocity.x > 60.0, 10)
	_check("kosuya kalkista kucuk toz, eski gri toz yok", _crumbs() == _total(rules.step) and _grains() == 0, _crumbs())
	await _frames(3)
	_snap()
	await _frames(40)
	_check("kosarken yalniz adimin ince tozu", _grains() == 0 and _crumbs() <= _total(rules.step) * 2, [_grains(), _crumbs()])
	Input.action_release(&"move_right")
	await _until(func() -> bool: return player.velocity.x < 1.0, 10)
	_check("ani durusta frenin tozu", _crumbs(0.12) >= _total(rules.skid) and _grains() == 0, _crumbs(0.12))
	await _frames(3)
	_snap()
	await _frames(40)
	player.global_position.y -= 2.0
	await _frames(20)
	_check("alcaktan dususte toz yok", _grains() == 0, _grains())


func _ghosts() -> int:
	return room.find_children("*", "CanvasGroup", false, false).size()


func _check_dash() -> void:
	await _open()
	print("       ekran olcegi ", get_tree().root.get_final_transform().get_scale().x, ", ince piksel ", PixelGrid.fit(effects, 0.5), " birim")
	_check("cizgiler karakterin arkasinda cizilir", effects.speed_lines.get_index() < player.visual.get_index())
	var ground := await _watch_dash("yerde", 1.0)
	_check("yerde dash baslarken toz patlar", ground.dust == effects.dash_dust.count, ground.dust)
	await _frames(40)
	Input.action_press(&"jump")
	await _until(func() -> bool: return player.velocity.y > -60.0 and not player.is_on_floor(), 60)
	Input.action_release(&"jump")
	await _frames(1)
	var air := await _watch_dash("havada", 1.0)
	_check("havada dash'te toz yok", air.dust == 0, air.dust)
	for i in ground.panels.size():
		dash_panels.append(ground.panels[i])
		dash_panels.append(air.panels[i])
	await _frames(60)
	await _watch_dash("sola", -1.0)
	await _frames(60)
	_check("siluet kopyalari varsayilan kapali", _ghosts() == 0, _ghosts())
	player.fx.ghost_trail = true
	_tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH, 10)
	await _frames(7)
	_check("siluet izi ayarla geri acilir", _ghosts() >= 2, _ghosts())
	_check("dash govdeyi boyamaz", player.state == Player.State.DASH and _overlay() == 0.0, _overlay())
	await _frames(60)
	player.fx.dash_tint = true
	_tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH, 10)
	await _frames(3)
	var tinted := _overlay()
	await _until(func() -> bool: return player.state != Player.State.DASH, 60)
	_check("dash boyamasi ayarla geri acilir, bitince silinir", tinted == player.fx.overlay_strength and _overlay() == 0.0, [tinted, _overlay()])
	player.fx.dash_tint = false
	await _frames(40)
	player.take_damage(1, player.global_position.x + 10.0)
	await _frames(60)
	_check("darbe alinca cizgi kalmaz", not effects.speed_lines.is_playing())


func _overlay() -> float:
	var amount: Variant = ((player.visual.get_node("Body") as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"overlay_amount")
	return 0.0 if amount == null else amount


## Bir dash'i baştan sona izler: çizgi sayısı, yeri ve ömrü; baş, orta, son ve sönme görüntüleri
func _watch_dash(label: String, direction: float) -> Dictionary:
	var lines := effects.speed_lines
	var result := {"dust": 0, "panels": []}
	player.facing = direction
	var anchor := player.global_position
	_tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH, 10)
	result.dust = _grains()
	var count := lines._lines.size()
	var behind := true
	var within_body := true
	var life := 0
	while lines.is_playing() and life < 60:
		if life in [1, 5, 9, 12]:
			result.panels.append(_compose(DASH_VIEW, anchor))
		for rect: Rect2 in lines.pixels():
			var front := rect.end.x if direction > 0.0 else rect.position.x
			behind = behind and (player.global_position.x - front) * direction >= 4.0
			within_body = within_body and rect.position.y > anchor.y - 37.0 and rect.end.y < anchor.y
		await late.done
		life += 1
	_check("%s: 4-6 cizgi" % label, count >= 4 and count <= 6, count)
	_check("%s: cizgiler hep karakterin gerisinde, govde yuksekliginde" % label, behind and within_body)
	_check("%s: cizgi omru dash + ~80 ms" % label, absf(life / 60.0 - player.dash.dash_duration - 0.08) < 0.035, roundi(life * 1000.0 / 60.0))
	return result


# ---------------- Havada vuruş ve aşağı vuruş ----------------

func _snap_air() -> void:
	air_panels.append(_compose(AIR_VIEW, Vector2(player.global_position.x, effects._foot.y)))


func _dummy() -> Node2D:
	return room.get_node("Dummy1") as Node2D


## Oyuncuyu x'e koyup zıplatır, yükseliş hızı rise'ın altına inince döner
func _jump_at(x: float, rise: float) -> void:
	player.global_position = Vector2(x, 238.0)
	player.velocity = Vector2.ZERO
	await _frames(20)
	Input.action_press(&"jump")
	await _until(func() -> bool: return not player.is_on_floor(), 10)
	await _until(func() -> bool: return player.velocity.y > -rise, 60)
	Input.action_release(&"jump")


func _press_plunge() -> void:
	Input.action_press(&"move_down")
	await _tap(&"attack")
	Input.action_release(&"move_down")


func _in_plunge() -> bool:
	return player.state == Player.State.PLUNGE


func _check_air_attack() -> void:
	await _open()
	player.facing = 1.0
	await _jump_at(140.0, 200.0)
	_tap(&"attack")
	await _until(func() -> bool: return player.combat.is_attacking(), 10)
	_check("havada vurus: kombo yerine hava klibi", player.combat.move == PlayerCombat.Move.AIR and player.visual.clip.clip_name == &"air_attack", player.visual.clip.clip_name)
	_snap_air()
	await _until(_active, 20)
	_check("hava izi isabet karesiyle ayni anda", effects.trail._index == AIR_ARC and effects.trail._elapsed == 0.0 and player.visual.frame == 2, player.visual.frame)
	var shape := player.combat.hitbox_shape
	var area := Rect2(shape.global_position - player.global_position - (shape.shape as RectangleShape2D).size / 2.0, (shape.shape as RectangleShape2D).size)
	_check("namlu vurus alaninin icinde", area.has_point(Vector2(37.4, -34.8)) and area.has_point(Vector2(23.3, -28.9)), area)
	_snap_air()
	await _frames(2)
	_snap_air()
	await _frames(6)
	_snap_air()
	await _until(player.is_on_floor, 90)
	await _frames(20)
	# Aynı zıplamada yinelenir; düz zıplama ne kadar sürüyorsa havada vuruşla da o kadar
	var strikes := [0]
	var counted := false
	_hold_jump()
	for i in 90:
		if not player.is_on_floor() and i % 4 == 0:
			_tap(&"attack")
		var active := _active() and player.combat.move == PlayerCombat.Move.AIR
		strikes[0] += int(active and not counted)
		counted = active
		await late.done
		if player.is_on_floor() and i > 10:
			break
	_release()
	_check("ayni ziplamada en az iki havada vurus", strikes[0] >= 2, strikes[0])
	await _frames(60)
	# Koşu hızı korunur
	player.global_position = Vector2(112.0, 238.0)
	Input.action_press(&"move_right")
	await _frames(15)
	Input.action_press(&"jump")
	await _frames(8)
	_tap(&"attack")
	await _until(_active, 20)
	_check("havada vurus kosu hizini kesmez", player.velocity.x >= player.movement.max_speed - 1.0, player.velocity.x)
	_release()
	await _frames(60)
	# İnince toparlanma beklenmez
	await _jump_at(140.0, 0.0)
	await _until(func() -> bool: return player.global_position.y > 238.0 - 22.0 and player.velocity.y > 0.0, 60)
	_tap(&"attack")
	var air_frames := 0
	while not player.is_on_floor() and air_frames < 60:
		await late.done
		air_frames += int(player.visual.clip.clip_name == &"air_attack")
	var grounded := 0
	var ground_clips := {}
	var phases: Array[PlayerCombat.Phase] = []
	while player.state == Player.State.ATTACK and grounded < 60:
		ground_clips[player.visual.clip.clip_name] = true
		if not player.combat.phase in phases:
			phases.append(player.combat.phase)
		await late.done
		grounded += 1
	_check("inince hava durusu kesilir", ground_clips.keys() == [&"jump_land"] and air_frames > 0, ground_clips.keys())
	_check("inince havada vurusun asamalari surer", phases.slice(0, 2) == [PlayerCombat.Phase.STARTUP, PlayerCombat.Phase.ACTIVE], phases)
	_check("inince toparlanma beklenmez", grounded <= 9, "%d ms" % roundi(grounded * 1000.0 / 60.0))
	await _frames(30)
	# İsabet
	var hits: Array[HitData] = []
	(_dummy().get_node("Hurtbox") as Hurtbox).hit_received.connect(func(hit: HitData) -> void: hits.append(hit))
	player.facing = 1.0
	await _jump_at(_dummy().global_position.x - 28.0, 0.0)
	await _until(func() -> bool: return player.velocity.y > 120.0, 60)
	_tap(&"attack")
	await _until(player.is_on_floor, 90)
	_check("havada vurus kuklaya 1 kez, 1. vurus hasariyla deger", hits.size() == 1 and hits[0].damage == player.combat.combo.steps[0].damage, hits.size())
	await _frames(40)


func _hold_jump() -> void:
	Input.action_press(&"jump")


func _check_plunge() -> void:
	await _open()
	player.facing = 1.0
	await _jump_at(140.0, 60.0)
	var x := player.global_position.x
	var top := player.global_position.y
	_press_plunge()
	await _until(_in_plunge, 10)
	_check("asagi + vurus: asagi vurus klibi", _in_plunge() and player.visual.clip.clip_name == &"plunge", player.visual.clip.clip_name)
	var hang := 0
	while not player.plunge.diving and hang < 30:
		if hang == 2:
			_snap_air()
		await late.done
		hang += 1
	_check("asili kalma ~80 ms", absf(hang * 1000.0 / 60.0 - player.plunge.hang_time * 1000.0) <= 17.0, roundi(hang * 1000.0 / 60.0))
	_check("inis: tutulan kare, normal dusus sinirindan hizli", player.visual.frame == 3 and player.velocity.y > player.movement.max_fall_speed and absf(player.global_position.y - top) < 14.0, player.velocity)
	var lines_ok := true
	var fall := 0
	while _in_plunge() and fall < 60:
		if fall == 2:
			_snap_air()
		for rect: Rect2 in effects.dive_lines.pixels():
			lines_ok = lines_ok and rect.size.y >= rect.size.x and rect.end.y < player.global_position.y and absf(rect.get_center().x - x) < 16.0
		lines_ok = lines_ok and effects.dive_lines.is_playing()
		await late.done
		fall += 1
	_check("inerken dikey cizgiler karakterin arkasinda ve ustunde", lines_ok, "%d kare" % fall)
	_check("dumduz iner, yere carpar", player.is_on_floor() and absf(player.global_position.x - x) < 1.0 and player.visual.clip.clip_name == &"plunge_land" and player.visual.frame == 0, player.visual.clip.clip_name)
	_check("carpisma tozu iki yana, siradan inis tozu eklenmez", _grains() == effects.slam_dust.count, _grains())
	_check("carpista kilic izi yok", not effects.trail.is_playing())
	var froze := false
	var shook := false
	for i in 8:
		froze = froze or Engine.time_scale == 0.0
		shook = shook or player.camera.offset != Vector2.ZERO
		if i in [2, 6]:
			_snap_air()
		await late.done
	_check("bosa carpista kisa duraksama ve sarsinti", froze and shook, [froze, shook])
	await _frames(10)
	_check("duran oyuncuda dogrulma surer, oyuncu serbest", player.state == Player.State.MOVE and player.visual.clip.clip_name == &"plunge_land", player.visual.clip.clip_name)
	_check("sarsinti ve duraksama biter", Engine.time_scale == 1.0 and player.camera.offset == Vector2.ZERO)
	var rise := {}
	var rise_ticks := 0
	var order: Array[StringName] = []
	for i in 40:
		var clip := player.visual.clip.clip_name
		if not clip in order:
			order.append(clip)
		if clip == &"plunge_rec":
			rise_ticks += 1
			if not rise.has(player.visual.frame):
				_snap_air()
			rise[player.visual.frame] = true
		await late.done
	_check("carpistan sonra kalkis (4 kare, ~150 ms), sonra bekleme", order == [&"plunge_land", &"plunge_rec", &"idle"] and rise.size() == 4 and absf(rise_ticks / 60.0 - 0.15) < 0.025, [order, roundi(rise_ticks * 1000.0 / 60.0)])
	# İsabet: iki yandaki hedef, dışa savrulur
	for side: float in [-1.0, 1.0]:
		var hits: Array[HitData] = []
		var collect := func(hit: HitData) -> void: hits.append(hit)
		var hurtbox := _dummy().get_node("Hurtbox") as Hurtbox
		hurtbox.hit_received.connect(collect)
		player.facing = 1.0
		await _jump_at(_dummy().global_position.x - side * 22.0, 60.0)
		_press_plunge()
		await _until(_in_plunge, 10)
		var early := 0
		while _in_plunge():
			early = hits.size()
			await late.done
		await _frames(30)
		hurtbox.hit_received.disconnect(collect)
		_check("carpis %s hedefe 1 kez, 3. vurus hasariyla, disa savurur" % ("ondeki" if side > 0.0 else "arkadaki"), early == 0 and hits.size() == 1
				and hits[0].damage == player.combat.combo.steps[2].damage and hits[0].direction == side, hits.size())
	await _frames(40)


func _check_plunge_exits() -> void:
	for action: StringName in [&"move_right", &"dash", &"jump", &"attack"]:
		await _plunge_down()
		var waited := 0
		if action == &"move_right":
			Input.action_press(action)
		while waited < 60 and not _left_slam(action):
			if action != &"move_right" and waited % 4 == 0:
				_tap(action)
			await late.done
			waited += 1
		_release()
		_check("carpistan cikis: %s" % action, waited <= 12, "%d ms" % roundi(waited * 1000.0 / 60.0))
		await _frames(60)
	# Ayağa kalkış her karesinde kesilir
	var stuck := {}
	for action: StringName in [&"move_right", &"dash", &"jump", &"attack"]:
		for target: int in 4:
			await _plunge_down()
			var reached := await _until(func() -> bool: return player.visual.clip.clip_name == &"plunge_rec" and player.visual.frame == target, 60)
			Input.action_press(action)
			await _frames(3)
			var shown := player.visual.clip.clip_name
			var expected: StringName = {&"move_right": &"run_v3", &"dash": &"dash", &"jump": &"jump_rise", &"attack": &"attack_1"}[action]
			if not reached or shown != expected:
				stuck[[action, target]] = [reached, shown]
			_release()
			await _frames(60)
	_check("kalkisi yurume, dash, ziplama ve vurus her karede keser", stuck.is_empty(), stuck)
	# Havada vuruşun toparlanması aşağı vuruşa bağlanır
	await _jump_at(140.0, 260.0)
	_tap(&"attack")
	await _until(func() -> bool: return player.combat.in_recovery(), 30)
	_press_plunge()
	_check("havada vurustan asagi vurusa gecilir", await _until(_in_plunge, 4))
	await _frames(60)
	# Yerde AŞAĞI + vuruş sıradan kombodur
	await _press_plunge()
	_check("yerde asagi + vurus sıradan vurus", player.combat.move == PlayerCombat.Move.COMBO and player.state == Player.State.ATTACK)
	await _frames(60)
	# Darbe inişi keser
	await _jump_at(140.0, 60.0)
	_press_plunge()
	await _until(func() -> bool: return player.plunge.diving, 20)
	player.take_damage(1, player.global_position.x + 10.0)
	await _frames(3)
	_check("darbe inisi keser", player.state == Player.State.HURT and not player.plunge.diving, player.state)
	await _frames(60)
	_check("darbeden sonra cizgi kalmaz, oyun surer", not effects.dive_lines.is_playing() and player.state == Player.State.MOVE)


func _plunge_down() -> void:
	await _jump_at(140.0, 60.0)
	_press_plunge()
	await _until(_in_plunge, 10)
	await _until(func() -> bool: return not _in_plunge(), 60)


func _left_slam(action: StringName) -> bool:
	match action:
		&"move_right":
			return player.velocity.x > 60.0
		&"dash":
			return player.state == Player.State.DASH
		&"jump":
			return player.velocity.y < 0.0
	return player.combat.is_attacking() and player.combat.move == PlayerCombat.Move.COMBO


# ---------------- Ağır vuruş ----------------

func _is_heavy() -> bool:
	return player.combat.is_attacking() and player.combat.move == PlayerCombat.Move.HEAVY


## Oyuncuyu yerde durdurup tuşa basar ve basılı bırakır
func _hold_attack(x: float = 140.0) -> void:
	_release()
	await _frames(45)
	player.global_position = Vector2(x, 238.0)
	player.velocity = Vector2.ZERO
	player.facing = 1.0
	await _frames(10)
	Input.action_press(&"attack")


func _check_heavy() -> void:
	await _open()
	# Kısa basış: kombo aynen, hazırlık görünmez
	await _hold_attack()
	var clips := {}
	for i in 60:
		if i == 9:
			Input.action_release(&"attack")
		clips[player.visual.clip.clip_name] = true
		await late.done
	_check("150 ms'lik basis yalniz 1. vurus", not clips.has(&"heavy_windup") and not clips.has(&"heavy") and clips.has(&"attack_1_rec"), clips.keys())
	# Basılı tutma, baştan sona
	await _hold_attack()
	await _frames(2)
	_check("basinca ilk vurus beklemeden cikar", player.combat.is_attacking() and player.combat.move == PlayerCombat.Move.COMBO)
	var held := 2
	var ended := 0                           # basışın çıkardığı vuruşun bittiği kare
	var early := 0                           # o vuruş sürerken görünen hazırlık karesi: olmamalı
	var windup := {}
	while not _is_heavy() and held < 60:
		if ended == 0 and not player.combat.is_attacking():
			ended = held
		early += int(ended == 0 and player.visual.clip.clip_name == &"heavy_windup")
		if player.visual.clip.clip_name == &"heavy_windup":
			if not windup.has(player.visual.frame):
				heavy_panels.append(_compose(VIEW, player.global_position))
			windup[player.visual.frame] = true
		await late.done
		held += 1
	_check("agir vurus ilk vurus bittikten ~350 ms sonra, basistan ~620 ms sonra", absf((held - ended) / 60.0 - player.combat.hold.time) <= 0.035 and absf(held / 60.0 - 0.62) <= 0.04, [roundi((held - ended) * 1000.0 / 60.0), roundi(held * 1000.0 / 60.0)])
	_check("hazirligin dort karesi de gorunur, ilk vurus surerken hicbiri", windup.keys() == [0, 1, 2, 3] and early == 0, [windup.keys(), early])
	await _until(_active, 20)
	_check("agir iz isabet karesiyle ayni anda", effects.trail._index == HEAVY_ARC and effects.trail._elapsed == 0.0
			and player.visual.clip.clip_name == &"heavy" and player.visual.frame == 2, [player.visual.clip.clip_name, player.visual.frame])
	var shape := player.combat.hitbox_shape
	var size := (shape.shape as RectangleShape2D).size
	var area := Rect2(shape.global_position - player.global_position - size / 2.0, size)
	var inside := true
	for ratio: float in [0.55, 0.7, 0.85, 0.95]:
		inside = inside and area.has_point(effects.trail.arcs[HEAVY_ARC].tip_at(ratio) * effects.trail.source_scale)
	_check("onden inen kilic yolu vurus alaninin icinde", inside, area)
	heavy_panels.append(_compose(VIEW, player.global_position))
	await _frames(2)
	heavy_panels.append(_compose(VIEW, player.global_position))
	await _until(func() -> bool: return player.combat.in_recovery(), 20)
	await _frames(8)
	_check("toparlanma klibi", player.visual.clip.clip_name == &"heavy_rec", player.visual.clip.clip_name)
	heavy_panels.append(_compose(VIEW, player.global_position))
	await _frames(8)
	heavy_panels.append(_compose(VIEW, player.global_position))
	await _until(func() -> bool: return player.state == Player.State.MOVE, 30)
	var again := false
	for i in 60:
		again = again or player.state != Player.State.MOVE
		await late.done
	_check("basili kalan tus yinelemez", not again)
	# İsabet
	var combat := player.combat
	var hits: Array[HitData] = []
	var log_hit := func(hit: HitData) -> void: hits.append(hit)
	var hurtbox := _dummy().get_node("Hurtbox") as Hurtbox
	hurtbox.hit_received.connect(log_hit)
	await _hold_attack(_dummy().global_position.x - 34.0)
	await _until(_is_heavy, 60)
	await _until(func() -> bool: return hits.size() == 2, 30)
	var froze := 0
	var shook := false
	for i in 14:
		froze += int(Engine.time_scale == 0.0)
		shook = shook or player.camera.offset != Vector2.ZERO
		await late.done
	await _frames(30)
	hurtbox.hit_received.disconnect(log_hit)
	_check("kuklaya bir ilk vurus, bir agir vurus", hits.size() == 2 and hits[0].damage == 1 and hits[1].damage == combat.heavy_step.damage, hits.size())
	_check("hasar 3. vurusun ustunde", combat.heavy_step.damage > combat.combo.steps[2].damage, combat.heavy_step.damage)
	_check("isabette duraksama ve sarsinti, bitiriciden guclu", froze >= 1 and shook and combat.heavy_step.hitstop > player.fx.hitstop_heavy
			and combat.heavy_step.shake > player.fx.shake_heavy, [froze, shook])
	_check("duraksama ve sarsinti biter", Engine.time_scale == 1.0 and player.camera.offset == Vector2.ZERO)
	# Kombonun sonunda basılı kalırsa bitiriciye bağlanır
	await _hold_attack()
	for i in 2:
		await _frames(3)
		Input.action_release(&"attack")
		await _until(func() -> bool: return combat.in_recovery(), 30)
		await _frames(3)
		Input.action_press(&"attack")
		await _until(func() -> bool: return combat._index == i + 1 and combat.phase == PlayerCombat.Phase.STARTUP, 30)
	var third := combat._index == 2
	await _until(func() -> bool: return not combat.is_attacking(), 40)
	var waited := 0
	while not _is_heavy() and waited < 40:
		waited += 1
		await late.done
	_check("3. vurusta basili tutunca agir vurusa baglanir, vurus bittikten ~350 ms sonra", third and _is_heavy() and absf(waited / 60.0 - combat.hold.time) <= 0.035, roundi(waited * 1000.0 / 60.0))
	_release()
	await _frames(40)
	Input.action_press(&"attack")
	await _frames(2)
	Input.action_release(&"attack")
	_check("agir vurustan sonra kombo bastan", combat._index == 0 and combat.move == PlayerCombat.Move.COMBO)


func _check_heavy_exits() -> void:
	# Hazırlıktan vazgeçme: tuş basılı kalsa da ağır vuruş çıkmaz
	for action: StringName in [&"attack", &"move_left", &"dash", &"jump"]:
		await _hold_attack()
		await _until(func() -> bool: return player.combat.is_charging(), 40)
		await _frames(3)
		if action == &"attack":
			Input.action_release(action)
		else:
			Input.action_press(action)
		var heavy := false
		var reacted := 0
		for i in 50:
			heavy = heavy or _is_heavy()
			if reacted == 0 and _moved_on(action):
				reacted = i + 1
			await late.done
		_check("hazirlik iptali: %s" % ("tusu birakmak" if action == &"attack" else String(action)), not heavy and (action == &"attack" or (reacted > 0 and reacted <= 12)), "%d ms" % roundi(reacted * 1000.0 / 60.0))
	# Kalkışı (60 ms) dash ve zıplama keser
	for action: StringName in [&"dash", &"jump"]:
		await _hold_attack()
		await _until(_is_heavy, 60)
		Input.action_press(action)
		var struck := false
		for i in 12:
			struck = struck or (_is_heavy() and _active())
			await late.done
		_check("agir vurusun kalkisi %s ile kesilir" % action, not struck and not _is_heavy())
	# Önceden basılı yön hazırlığı bozmaz, oyuncu yürür
	await _hold_attack()
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.combat.is_charging() and player.state == Player.State.MOVE, 60)
	await _frames(3)
	_check("hazirlanirken kosulur, durus daha gorunmez", player.velocity.x > 60.0 and player.visual.clip.clip_name == &"run_v3", [player.velocity.x, player.visual.clip.clip_name])
	var posed := 0
	for i in 30:
		if _is_heavy():
			break
		posed += int(player.visual.clip.clip_name == &"heavy_windup")
		await late.done
	_check("yururken de agir vurus cikar, durus yalniz hemen once", _is_heavy() and posed >= 2 and posed <= 5, posed)
	await _until(func() -> bool: return player.combat.in_recovery(), 30)
	var since := 0
	Input.action_release(&"attack")
	while player.velocity.x < 100.0 and since < 30:
		await late.done
		since += 1
	_check("toparlanirken yurunur", since <= 6 and player.state == Player.State.MOVE and player.visual.clip.clip_name == &"run_v3", "%d ms" % roundi(since * 1000.0 / 60.0))
	while not player.combat.is_attacking() and since < 60:
		if since % 4 == 0:
			_tap(&"attack")
		await late.done
		since += 1
	_check("yeni vurus toparlanma suresini bekler", absf(since / 60.0 - player.combat.heavy_step.recovery) <= 0.07, "%d ms" % roundi(since * 1000.0 / 60.0))
	# Havada yok; havada basılı tutulan tuş inince de ağır vuruş çıkarmaz
	_release()
	await _frames(45)
	await _jump_at(140.0, 200.0)
	Input.action_press(&"attack")
	var seen := false
	for i in 90:
		seen = seen or _is_heavy() or player.combat.is_charging()
		await late.done
	_check("havada ve inince agir vurus yok", not seen)
	# Darbe hazırlığı keser
	await _hold_attack()
	await _until(func() -> bool: return player.combat.is_charging(), 40)
	player.take_damage(1, player.global_position.x + 10.0)
	seen = false
	for i in 60:
		seen = seen or _is_heavy()
		await late.done
	_check("darbe hazirligi keser", not seen and player.state == Player.State.MOVE)
	_release()
	await _frames(60)


func _moved_on(action: StringName) -> bool:
	match action:
		&"move_left":
			return player.velocity.x < -60.0
		&"dash":
			return player.state == Player.State.DASH
		&"jump":
			return player.velocity.y < 0.0
	return false


# ---------------- Tutunup çıkma ----------------

const BLOCK := Rect2(1108, 190, 64, 48)          ## Tam zıplamayla çıkılan blok
const RUN_UP := 36.0                             ## İnce platforma bu kadar uzaktan koşup zıplanır
const RUN_UP_ONE_WAY := 26.0                     ## Tek yönlü platform gövdeyi yanda tutmaz: daha yakından
const TALL := Rect2(-144, 148, 64, 90)           ## Yalnız asılarak çıkılan blok


func _climbing() -> bool:
	return player.state == Player.State.CLIMB


## Engele dayanıp zıplar, asılınca ya da süre dolunca döner; toward 0: yön tuşu yok. Tuşlar basılı kalır.
func _hop(x: float, toward: float, frames: int = 8, floor_y: float = 238.0) -> void:
	_release()
	await _frames(20)
	player.global_position = Vector2(x, floor_y)
	player.velocity = Vector2.ZERO
	await _frames(20)
	if toward != 0.0:
		Input.action_press(&"move_right" if toward > 0.0 else &"move_left")
	Input.action_press(&"jump")
	await _until(_climbing, frames)


## Tutundu mu; tutunmadıysa yere inene kadar bekler
func _grabs() -> bool:
	for i in 60:
		if _climbing():
			return true
		if player.is_on_floor():
			return false
		await late.done
	return false


func _solid(rect: Rect2, one_way: bool = false) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.one_way_collision = one_way
	body.add_child(shape)
	body.position = rect.get_center()
	room.add_child(body)
	return body


func _snap_climb() -> void:
	var corner := player.climb.corner
	var panel := Image.create_empty(int(CLIMB_VIEW.size.x) * ZOOM, int(CLIMB_VIEW.size.y) * ZOOM, false, Image.FORMAT_RGBA8)
	panel.fill(Color(0.16, 0.18, 0.24))
	var block := Rect2((Vector2(0.0 if player.climb.side > 0.0 else -64.0, 0.0) - CLIMB_VIEW.position) * ZOOM, Vector2(64, 90) * ZOOM)
	Snapshot.blend(panel, block, Color(0.42, 0.43, 0.45))
	Snapshot.paint(panel, player, (player.global_position - corner - CLIMB_VIEW.position) * ZOOM, ZOOM)
	climb_panels.append(panel)


func _inside_block() -> bool:
	var box := Rect2(player.global_position + Vector2(-7, -30), Vector2(14, 30)).grow(-0.2)
	return box.intersects(TALL)


func _check_climb() -> void:
	var edge := _total((player.get_node(^"GroundDust") as GroundDust).rules.edge)
	await _open()
	for node: Node in room.get_children():
		if node is Enemy:
			node.free()                                # ölçüm darbeyle bölünmesin
	var climb := player.climb
	for toward: float in [1.0, -1.0]:
		var name := "saga" if toward > 0.0 else "sola"
		var wall := TALL.position.x if toward > 0.0 else TALL.end.x
		await _hop(wall - 7.2 * toward, toward, 30)
		_check("%s: tutunur" % name, _climbing(), player.state)
		_release()
		var height: float = climb._start.y - TALL.position.y
		_check("%s: kose ~46 birim yukaridayken, yukselirken" % name, climb.corner == Vector2(wall, TALL.position.y) and height >= climb.settings.max_height - 4.0 and height <= climb.settings.max_height, "%.1f" % height)
		await late.done
		var frames := {}
		var inside := false
		var anchored := true
		var jumped := 0.0
		var last := player.global_position
		var grab_grains := 0
		var dust := 0
		var ticks := 0
		while _climbing() and ticks < 60:
			if not frames.has(player.visual.frame):
				_snap_climb()
			frames[player.visual.frame] = true
			inside = inside or _inside_block()
			if climb._elapsed >= climb.settings.blend_time:
				anchored = anchored and player.visual.global_position.is_equal_approx(climb.target)
			if ticks < 6:
				grab_grains = maxi(grab_grains, _crumbs())
			else:
				dust = maxi(dust, _crumbs(0.04))
			jumped = maxf(jumped, player.global_position.distance_to(last))
			last = player.global_position
			await late.done
			ticks += 1
		_check("%s: klip bastan sona, ~365 ms" % name, frames.size() == 11 and absf(ticks / 60.0 - 0.365) < 0.04, [frames.keys(), roundi(ticks * 1000.0 / 60.0)])
		_check("%s: gorsel kokte sabit, govde engele girmez, kamera sicramaz" % name, anchored and not inside and jumped < 6.5, "%.1f birim/kare" % jumped)
		_check("%s: blogun ustunde durur" % name, player.is_on_floor() and player.global_position.distance_to(climb.target) < 0.2 and player.state == Player.State.MOVE, player.global_position)
		_check("%s: tutunma aninda ve varista toz" % name, grab_grains == edge and dust == edge and _grains() == 0, [grab_grains, dust])
		await _frames(2)
		_check("%s: bitince bekleme, gorsel yerinde" % name, player.visual.clip.clip_name == &"idle" and player.visual.position == Vector2.ZERO, player.visual.clip.clip_name)
	# Kule: alçak tavanın sağındaki boşluğa düşerken
	_release()
	player.global_position = Vector2(1266, 130)
	player.velocity = Vector2.ZERO
	Input.action_press(&"move_right")
	await _frames(2)
	_check("kuleye yanindan duserken tutunur", await _grabs() and player.climb.corner == Vector2(1274, 118), player.climb.corner)
	_release()
	await _frames(40)


func _check_climb_refusals() -> void:
	var left := TALL.position.x - 7.2
	await _hop(left, 0.0, 30)
	_check("tutunmaz: yon tusu yok", not await _grabs())
	await _hop(left, 1.0)
	Input.action_release(&"move_right")
	Input.action_press(&"move_left")
	_check("tutunmaz: ters yon", not await _grabs())
	await _hop(left, 1.0)
	Input.action_press(&"move_down")
	_check("tutunmaz: asagi basili", not await _grabs())
	await _hop(left, 1.0)
	Input.action_release(&"jump")
	_check("tutunmaz: kisa ziplayista kose cok yukarida", not await _grabs())
	await _hop(BLOCK.position.x - 7.2, 1.0)
	Input.action_release(&"jump")
	_check("alcak bloga kisa ziplayista asilinmaz", not await _grabs())
	var ceiling := _solid(Rect2(-140, 108, 40, 12))  # bloğun üstünde 28 birim boşluk kalır
	await _hop(left, 1.0, 30)
	_check("tutunmaz: ustte ayakta duracak yer yok", not await _grabs())
	ceiling.free()
	# Vuruş, yere çakış, dash, darbe
	for action: StringName in [&"attack", &"plunge", &"dash", &"hurt"]:
		await _hop(left, 1.0, 11)
		if action == &"hurt":
			player.take_damage(1, player.global_position.x - 10.0)
		elif action == &"plunge":
			_press_plunge()
		else:
			_tap(action)
		var before := player.state
		var wrong := false
		var seen := {}
		for i in 40:
			await get_tree().physics_frame
			seen[player.state] = true
			wrong = wrong or (_climbing() and before in [Player.State.DASH, Player.State.PLUNGE, Player.State.HURT])
			before = player.state
		_check("tutunma %s hareketini kesmez" % action, not wrong and seen.size() >= 2, seen.keys())
	_release()
	await _frames(60)
	player.climb.ledge_climb_enabled = false
	await _hop(left, 1.0, 30)
	_check("ayar kapaliyken tutunmaz", not await _grabs())
	player.climb.ledge_climb_enabled = true


## Boş zeminde geçici bir platform kurar, yandan zıplar; asıldı ve üstünde durduysa true
func _climbs_onto(rect: Rect2, one_way: bool, toward: float, closed: bool = false) -> bool:
	var extra := _solid(rect, one_way)
	if closed:
		extra.add_to_group(PlayerLedgeClimb.NO_LEDGE_GROUP)
	var edge := rect.position.x if toward > 0.0 else rect.end.x
	await _hop(edge - (RUN_UP_ONE_WAY if one_way else RUN_UP) * toward, toward, 40)       # dibinden zıplayan ince platformun altına girer
	var hung := await _grabs()
	_release()
	if hung:
		await _until(func() -> bool: return not _climbing(), 60)
		await _frames(10)
		hung = player.is_on_floor() and absf(player.global_position.y - rect.position.y) < 0.3
	else:
		await _frames(40)
	extra.free()
	return hung


func _check_thin_ledges() -> void:
	const X := -36.0
	for item: Array in [["4 kalin", 4.0, false], ["12 kalin", 12.0, false], ["oyunun asili platformu (16)", 16.0, false], ["tek yonlu 4", 4.0, true],
			["tek yonlu 12", 12.0, true], ["tek yonlu 80", 80.0, true], ["dolu 80", 80.0, false]]:
		for toward: float in [1.0, -1.0]:
			_check("tutunur, ustunde durur: %s, %s" % [item[0], "saga" if toward > 0.0 else "sola"], await _climbs_onto(Rect2(X, 158, 36, item[1]), item[2], toward))
	_check("tutunur: bir karo genis (16) platform", await _climbs_onto(Rect2(X, 158, 16, 16), false, 1.0))
	_check("tutunmaz: ustu ayaga dar (8)", not await _climbs_onto(Rect2(X, 158, 8, 16), false, 1.0))
	for one_way: bool in [false, true]:
		_check("tutunmaz: no_ledge grubunda%s" % (" (tek yonlu)" if one_way else ""), not await _climbs_onto(Rect2(X, 158, 36, 12), one_way, 1.0, true))
		var low := true
		for height: float in [40.0, 44.0, 48.0, 50.0]:    # zıplayarak çıkılan ince platform
			low = low and not await _climbs_onto(Rect2(X, 238.0 - height, 36, 12), one_way, 1.0)
		_check("tutunmaz: ziplayarak cikilan ince platform (40-50)%s" % (" tek yonlu" if one_way else ""), low)
	var roof := _solid(Rect2(X, 118, 36, 12))          # platformun üstünde 28 birim boşluk
	_check("tutunmaz: ince platformun ustunde yer yok", not await _climbs_onto(Rect2(X, 158, 36, 12), false, 1.0))
	roof.free()
	# Altından ya da içinden geçerken: her kalkış yeri, her yön
	var through := {}
	for one_way: bool in [true, false]:
		for lift: float in [44.0, 60.0, 76.0]:
			var thin := _solid(Rect2(X, 238.0 - lift, 36, 12), one_way)
			for x: float in [X - 5.0, X + 2.0, X + 12.0, X + 20.0, X + 26.0, X + 34.0, X + 41.0]:
				for toward: float in [1.0, -1.0]:
					if (x < X and toward > 0.0) or (x > X + 36.0 and toward < 0.0):
						await _hop(x, 0.0, 40)                # kenarın altında, dik zıplar
					else:
						Input.action_press(&"jump")
						await _hop(x, toward, 14)             # platformdan çıkmadan
					if _climbing():
						through[[one_way, lift, x, toward]] = player.global_position
			_release()
			thin.free()
	_check("altindan ve icinden gecerken tutunmaz", through.is_empty(), through)
	# Boşluğun üstünde aynı yükseklikteki platforma yetişemeyen, düşerken kenarını yakalar
	var far := _solid(Rect2(X, 158, 36, 16))
	_release()
	player.global_position = Vector2(X - 7.5, 185)
	player.velocity = Vector2.ZERO
	Input.action_press(&"move_right")
	await _frames(1)
	_check("duserken ince platformun kenarini yakalar", await _grabs() and player.climb.corner == Vector2(X, 158), player.climb.corner)
	_release()
	await _frames(60)
	far.free()
	# 32'lik basamaktan 80'lik platforma (arada bir karo): zıplama yetiyorsa karışmaz, yetmiyorsa yakalar
	var step := _solid(Rect2(X - 40.0, 206, 24, 32))
	far = _solid(Rect2(X, 158, 36, 16))
	for full: bool in [true, false]:
		await _hop(X - 24.0, 1.0, 1, 206.0)
		await _frames(1 if full else 5)
		if not full:
			Input.action_release(&"jump")
		var hung := await _grabs()
		_check("basamaktan platforma: %s" % ("tam ziplama kesilmez" if full else "kisa ziplama kenari yakalar"), hung != full and (not full or player.global_position.y < 159.0), player.global_position)
		_release()
		await _frames(40)
	step.free()
	far.free()
	# Test odasının kendi platformları
	for item: Array in [["LedgeTooHigh", Vector2(48, 164), 1.0], ["LedgeTooHigh", Vector2(112, 164), -1.0], ["StepHigh", Vector2(404, 160), -1.0]]:
		var edge: Vector2 = item[1]
		await _hop(edge.x - RUN_UP * item[2], item[2], 40)
		_check("odadaki ince platforma tutunur: %s, %s" % [item[0], "saga" if item[2] > 0.0 else "sola"], await _grabs() and player.climb.corner == edge, player.climb.corner)
		_release()
		await _frames(40)
	await _hop(-208.0 + 7.2, -1.0, 30)
	_check("odadaki isaretli bloga (NoLedgeBlock) tutunmaz", not await _grabs())
	_release()
	await _frames(40)


func _check_climb_exits() -> void:
	var left := TALL.position.x - 7.2
	# Üste varınca yön, zıplama ve dash hemen çalışır; daha erken çalışmaz
	for action: StringName in [&"move_right", &"move_left", &"jump", &"dash"]:
		await _hop(left, 1.0, 30)
		await _grabs()
		_release()
		var ticks := 0
		while _climbing() and ticks < 40:
			if ticks == 17 or (ticks < 17 and action.begins_with("move")):
				Input.action_press(action)
			await get_tree().physics_frame
			ticks += 1
		await _frames(2)
		var started := absf(player.velocity.x) > 20.0 if action != &"jump" else player.velocity.y < 0.0
		_check("cikistan sonra hemen: %s" % action, started and ticks >= 21 and ticks <= 22 and (action != &"move_right" or player.visual.clip.clip_name == &"run_v3"), "%d ms, %s" % [roundi(ticks * 1000.0 / 60.0), player.visual.clip.clip_name])
	# Darbe her anında keser, gövde sıkışmaz
	var clean := true
	for moment: int in [2, 6, 10, 14, 17]:
		_release()
		await _frames(70)
		await _hop(left, 1.0, 30)
		await _grabs()
		_release()
		await _frames(moment)
		player._iframe_timer = 0.0
		player.health.fill()
		player.take_damage(1, player.global_position.x + 10.0)
		clean = clean and player.state == Player.State.HURT and not _inside_block()
		await _frames(3)
		clean = clean and player.visual.clip.clip_name == &"hurt" and player.visual.position == Vector2.ZERO
		await _frames(60)
		clean = clean and player.state == Player.State.MOVE and player.is_on_floor() and not _inside_block()
	_check("darbe cikisi keser, govde sikismaz", clean)
	# Oda değişimi
	await _frames(40)
	await _hop(left, 1.0, 30)
	await _grabs()
	_release()
	await _frames(4)
	player.place_at(Vector2(140, 238))
	await _frames(30)
	_check("isinlanma cikisi birakir", player.state == Player.State.MOVE and player.global_position.distance_to(Vector2(140, 238)) < 1.0, player.global_position)


## 44'ten 100 birime bütün yükseklikler: zıplayarak ya da asılarak çıkılır, arada boşluk kalmaz
func _check_heights() -> void:
	for run_up: float in [0.0, 30.0]:
		var name := "dayali" if run_up == 0.0 else "kosarak"
		var best := {"zipla": 0.0, "asil": 0.0}
		var lowest_hang := 999.0
		var gaps: Array[float] = []
		var heights: Array = range(44, 101, 1 if run_up == 0.0 else 3)
		heights.append_array([49.75, 50.25, 50.5, 50.75, 51.5, 94.5, 95.5])
		heights.sort()
		for height: float in heights:
			var wall := _solid(Rect2(-20.0, 238.0 - height, 60.0, height))
			await _hop(-27.2 - run_up, 1.0, 60 if run_up == 0.0 else 1)
			var hung := await _grabs()
			if not hung and player.global_position.y > 237.0 and run_up > 0.0:
				gaps.append(height)
			_release()
			await _until(func() -> bool: return not _climbing() and player.is_on_floor(), 60)
			if absf(player.global_position.y - (238.0 - height)) < 0.3:
				var how := "asil" if hung else "zipla"
				best[how] = maxf(best[how], height)
				if hung:
					lowest_hang = minf(lowest_hang, height)
			elif not gaps.has(height):
				gaps.append(height)
			wall.free()
		var top: float = best["asil"]
		_check("%s: cikilan en yuksek engel en az 90" % name, top >= 90.0, "ziplayarak %.2f, asilarak %.2f-%.2f" % [best["zipla"], lowest_hang, top])
		_check("%s: arada cikilamayan yukseklik yok" % name, gaps.all(func(h: float) -> bool: return h > top), gaps)


func _check_hurt_and_death() -> void:
	await _open()
	player.global_position = Vector2(140.0, 238.0)
	await _frames(20)
	player.take_damage(1, player.global_position.x + 10.0)
	await _frames(1)
	_check("darbe: kendi klibi bastan", player.visual.clip.clip_name == &"hurt" and player.visual.frame == 0, player.visual.clip.clip_name)
	var last := 0
	var final := 0
	var hidden := 0
	while player.state == Player.State.HURT:
		hidden += int(not player.visible)
		if player.visual.frame != last:
			_snap_air()
		last = player.visual.frame
		final = player.visual.clip.frame_count() - 1
		await late.done
	_check("darbe klibi sersemleme suresine sigar", last == final, [last, final])
	_check("sersemlerken yanip sonme yok", hidden == 0, hidden)
	var held := {}
	var air := 0
	while not player.is_on_floor() and air < 60:
		held[[player.visual.clip.clip_name, player.visual.frame]] = true
		await late.done
		air += 1
	_check("savrulma bitene kadar darbenin son karesi", air > 3 and held.keys() == [[&"hurt", final]], [air, held.keys()])
	var blinks := 0
	var left := roundi(player._iframe_timer * 60.0)
	for i in 60:
		var shown := player.visible
		await late.done
		blinks += int(player.visible != shown)
	_check("sonra dokunulmazlik boyunca yanip soner", blinks >= 5 and player.visible, [blinks, left])
	# Savrulurken kontrol geri gelir: dash ve vuruş hareketi hemen görünür
	player.take_damage(1, player.global_position.x + 10.0)
	await _until(func() -> bool: return player.state == Player.State.MOVE, 40)
	_tap(&"attack")
	_check("savrulurken vurus gorunur", await _until(func() -> bool: return player.visual.clip.clip_name == &"air_attack", 4), player.visual.clip.clip_name)
	await _frames(90)
	# Yüksekten düşerken darbe duruşunda kalmaz
	player.global_position.y = 120.0
	player.take_damage(1, player.global_position.x + 10.0)
	await _until(func() -> bool: return player.visual.clip.clip_name == &"jump_fall", 60)
	_check("uzun dususte dusme durusu", player.visual.clip.clip_name == &"jump_fall" and not player.is_on_floor(), player.visual.clip.clip_name)
	await _frames(90)
	await _watch_death("yerde")
	await _jump_at(140.0, 60.0)
	await _watch_death("havada")


## Öldürür, doğana kadar izler: yükselmez, yere değince yığılır, hareket bitmeden doğmaz
func _watch_death(label: String) -> void:
	var top := player.global_position.y
	var x := player.global_position.x
	var rose := 0.0
	var moved := 0.0
	var grounded := 0
	var early := false
	var finished := false
	player.take_damage(player.health.hp, player.global_position.x + 10.0)
	for i in 300:
		await late.done
		if player.state != Player.State.DEAD:
			break
		if label == "yerde" and i in [1, 25, 45, 77]:
			_snap_air()
		rose = maxf(rose, top - player.global_position.y)
		moved = maxf(moved, absf(player.global_position.x - x))
		var dying := player.visual.clip.clip_name == &"death"
		early = early or dying != player.is_on_floor()
		grounded += int(player.is_on_floor())
		finished = dying and player.visual.frame == player.visual.clip.frame_count() - 1
	var seconds := grounded / 60.0
	_check("%s olum: havaya savrulmaz, geriye hafif kayar" % label, rose < 0.5 and moved > 2.0 and moved < 40.0, "%.1f yukari, %.1f geri" % [rose, moved])
	_check("%s olum: yere degince yigilir" % label, not early)
	_check("%s olum: hareket bitince dogar" % label, finished and absf(seconds - player.respawn_delay) < 0.12 and player.state == Player.State.MOVE, "%.2f sn" % seconds)
	await _frames(90)


## Klipler paketlenmemiş olsa da hareketler çalışır, eski duruşlar görünür
func _check_missing_clips() -> void:
	var sprites := player.visual.sprites
	var all := sprites.clips.duplicate()
	var kept: Array[CharacterClip] = []
	for clip: CharacterClip in all:
		if not clip.clip_name in [&"air_attack", &"plunge", &"plunge_land", &"plunge_rec", &"hurt", &"death", &"heavy_windup", &"heavy", &"heavy_rec", &"ledge_climb"]:
			kept.append(clip)
	sprites.clips = kept
	await _open()
	var shown := {}
	await _jump_at(140.0, 200.0)
	_tap(&"attack")
	for i in 20:
		shown[player.visual.clip.clip_name] = true
		await late.done
	_press_plunge()
	for i in 40:
		shown[player.visual.clip.clip_name] = true
		await late.done
	_check("klip yoksa eski duruslar", shown.has(&"attack_1") and shown.has(&"jump_land") and not shown.has(&"air_attack") and not shown.has(&"plunge") and player.state == Player.State.MOVE, shown.keys())
	shown.clear()
	await _hold_attack()
	var struck := await _until(_is_heavy, 60)
	while _is_heavy():
		shown[player.visual.clip.clip_name] = true
		await late.done
	_release()
	var after := shown.keys()
	await _hop(TALL.position.x - 7.2, 1.0, 30)
	var hung := await _grabs()
	_release()
	await _frames(40)
	_check("tutunma klibi yoksa da cikar", hung and absf(player.global_position.y - TALL.position.y) < 0.2, player.global_position)
	shown.clear()
	for clip_name: StringName in after:
		shown[clip_name] = true
	_check("agir vurus klibi yoksa 1. vurusunki", struck and shown.keys() == [&"attack_1", &"attack_1_rec"], shown.keys())
	shown.clear()
	player.take_damage(1, player.global_position.x + 10.0)
	await _frames(70)
	player.take_damage(player.health.hp, player.global_position.x + 10.0)
	for i in 60:
		await late.done
		shown[player.visual.clip.clip_name] = true
	_check("darbe ve olum klibi yoksa eski cokmus durus", shown.has(&"jump_land") and not shown.has(&"death") and player.visual.frame == 2, shown.keys())
	sprites.clips.assign(all.filter(func(clip: CharacterClip) -> bool: return clip.clip_name != &"plunge_rec"))
	await _open()
	await _plunge_down()
	shown.clear()
	for i in 45:
		shown[player.visual.clip.clip_name] = true
		await late.done
	_check("kalkis klibi yoksa carpistan beklemeye", shown.keys() == [&"plunge_land", &"idle"], shown.keys())
	sprites.clips.assign(all)


# ---------------- Oynanış ----------------

func _check_gameplay_unchanged() -> void:
	var with_effects := await _record(true)
	var without := await _record(false)
	_check("efektler oynanisi degistirmez (konum, durum, asama)", with_effects == without and with_effects.size() == 460, with_effects.size())


func _record(keep_effects: bool) -> Array:
	await _open()
	if not keep_effects:
		effects.queue_free()
	var trace := []
	for frame in 460:
		match frame:
			5: Input.action_press(&"move_right")
			30, 45, 60, 150: Input.action_press(&"attack")
			33, 48, 63, 153: Input.action_release(&"attack")
			80: Input.action_release(&"move_right")
			100: Input.action_press(&"jump")
			120: Input.action_press(&"dash")
			123: Input.action_release(&"dash")
			125, 200, 290: Input.action_release(&"jump")
			180, 270: Input.action_press(&"jump")
			190, 285: Input.action_press(&"attack")
			193, 288: Input.action_release(&"attack")
			282: Input.action_press(&"move_down")
			289: Input.action_release(&"move_down")
			370: Input.action_press(&"attack")
			410: Input.action_release(&"attack")
		await get_tree().physics_frame
		trace.append([player.global_position, player.velocity, player.state, player.combat.phase])
	_release()
	return trace


func _check_box_player() -> void:
	var box := (load(PLAYER) as PackedScene).instantiate() as Player
	box.use_character_visual = false
	get_tree().root.add_child(box)
	await _frames(3)
	_check("renkli kutuda efekt yok, eski dikdortgen durur", not box.has_node("Effects") and box.combat.slash.self_modulate.a == 1.0)
	box.queue_free()


# ---------------- Önizleme ----------------

## Oyuncuyu ortalayan görüntü
func _snap() -> void:
	panels.append(_compose(VIEW, Vector2(player.global_position.x, effects._foot.y)))


func _compose(view: Rect2, anchor: Vector2) -> Image:
	var panel := Image.create_empty(int(view.size.x) * ZOOM, int(view.size.y) * ZOOM, false, Image.FORMAT_RGBA8)
	panel.fill(Color(0.16, 0.18, 0.24))
	var floor_y := roundi((effects._foot.y - anchor.y - view.position.y) * ZOOM)
	panel.fill_rect(Rect2i(0, floor_y, panel.get_width(), panel.get_height()), Color(0.3, 0.27, 0.25))
	var origin := (player.global_position - anchor - view.position) * ZOOM
	Snapshot.paint(panel, player, origin, ZOOM)
	return panel


func _save_preview(path: String, images: Array[Image], columns: int) -> void:
	var size := images[0].get_size() + Vector2i(8, 8)
	@warning_ignore("integer_division")
	var rows := (images.size() + columns - 1) / columns
	var sheet := Image.create_empty(size.x * columns, size.y * rows, false, Image.FORMAT_RGBA8)
	for i in images.size():
		@warning_ignore("integer_division")
		sheet.blit_rect(images[i], Rect2i(Vector2i.ZERO, images[i].get_size()), Vector2i(i % columns, i / columns) * size)
	sheet.save_png(path)
	print("onizleme: ", path, " ", sheet.get_size())
