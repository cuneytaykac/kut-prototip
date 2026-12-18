extends Node
## Oyuncu efektlerinin denetimi ve önizlemesi (pencere açmaz).
## godot --headless --fixed-fps 60 --path . res://tools/check_player_effects.tscn [-- önizleme.png dash_önizleme.png]
## Başsız kipte ekran çizilmez: önizleme, oyunun o an gösterdiği kare ve efekt piksellerinden birleştirilir.

const ROOM := "res://scenes/test_room.tscn"
const PLAYER := "res://scenes/player.tscn"
const HIT_FRAMES: Array[int] = [2, 1, 2]
const ZOOM := 8                                  ## Önizlemede bir dünya birimi kaç piksel
const VIEW := Rect2(-34, -54, 76, 60)            ## Yere son basılan noktaya göre görünen alan (birim)
const DASH_VIEW := Rect2(-46, -46, 144, 54)      ## Dash'in başladığı noktaya göre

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
	await _check_gameplay_unchanged()
	await _check_box_player()
	var args := OS.get_cmdline_user_args()
	if args:
		_save_preview(args[0], panels, 4)
		_save_preview(args[1], dash_panels, 2)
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
	get_tree().root.add_child(room)
	player = room.get_node("Player") as Player
	effects = player.get_node("Effects") as PlayerEffects
	await _frames(60)


func _frames(count: int) -> void:
	for i in count:
		await late.done


func _release() -> void:
	for action: StringName in [&"move_left", &"move_right", &"jump", &"dash", &"attack"]:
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
		_check("yay %d son karede de ucunda" % (i + 1), _tip_error(clip, HIT_FRAMES[i] + 1, arc, 1.0) <= 8.0, _tip_error(clip, HIT_FRAMES[i] + 1, arc, 1.0))


func _tip_error(clip: StringName, frame: int, arc: SwordTrailArc, ratio: float) -> float:
	var sheet := player.visual.layer_skin(&"blade").sheet_for(clip)
	var image := _cell_image(sheet, sheet.region(frame))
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


func _check_dust() -> void:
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
	_check("kosuya kalkista kucuk toz", _grains() == effects.run_start_dust.count, _grains())
	await _frames(3)
	_snap()
	await _frames(40)
	_check("kosarken toz yok", _grains() == 0, _grains())
	Input.action_release(&"move_right")
	await _until(func() -> bool: return player.velocity.x < 1.0, 10)
	_check("ani durusta kucuk toz", _grains() == effects.run_stop_dust.count, _grains())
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
	await _frames(40)
	player.take_damage(1, player.global_position.x + 10.0)
	await _frames(60)
	_check("darbe alinca cizgi kalmaz", not effects.speed_lines.is_playing())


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


# ---------------- Oynanış ----------------

func _check_gameplay_unchanged() -> void:
	var with_effects := await _record(true)
	var without := await _record(false)
	_check("efektler oynanisi degistirmez (konum, durum, asama)", with_effects == without and with_effects.size() == 240, with_effects.size())


func _record(keep_effects: bool) -> Array:
	await _open()
	if not keep_effects:
		effects.queue_free()
	var trace := []
	for frame in 240:
		match frame:
			5: Input.action_press(&"move_right")
			30, 45, 60, 150: Input.action_press(&"attack")
			33, 48, 63, 153: Input.action_release(&"attack")
			80: Input.action_release(&"move_right")
			100: Input.action_press(&"jump")
			120: Input.action_press(&"dash")
			123: Input.action_release(&"dash")
			125: Input.action_release(&"jump")
		await get_tree().physics_frame
		trace.append([player.global_position, player.velocity, player.state, player.combat.phase])
	_release()
	return trace


func _check_box_player() -> void:
	var box := (load(PLAYER) as PackedScene).instantiate() as Player
	get_tree().root.add_child(box)
	await _frames(3)
	_check("renkli kutuda efekt yok, eski dikdortgen durur", not box.has_node("Effects") and box.combat.slash.self_modulate.a == 1.0)
	box.queue_free()


# ---------------- Önizleme ----------------

func _cell_image(sheet: CharacterLayerSheet, region: Rect2) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(sheet.texture.resource_path))
	image.convert(Image.FORMAT_RGBA8)
	return image.get_region(Rect2i(region))


## Oyuncuyu ortalayan görüntü
func _snap() -> void:
	panels.append(_compose(VIEW, Vector2(player.global_position.x, effects._foot.y)))


func _compose(view: Rect2, anchor: Vector2) -> Image:
	var panel := Image.create_empty(int(view.size.x) * ZOOM, int(view.size.y) * ZOOM, false, Image.FORMAT_RGBA8)
	panel.fill(Color(0.16, 0.18, 0.24))
	var floor_y := roundi((effects._foot.y - anchor.y - view.position.y) * ZOOM)
	panel.fill_rect(Rect2i(0, floor_y, panel.get_width(), panel.get_height()), Color(0.3, 0.27, 0.25))
	var origin := (player.global_position - anchor - view.position) * ZOOM
	var lines := player.get_node("SpeedLines") as SpeedLines
	var streaks := lines.pixels()
	for rect: Rect2 in streaks:
		_blend(panel, Rect2(origin + (rect.position - player.global_position) * ZOOM, rect.size * ZOOM), streaks[rect])
	for ghost: CanvasGroup in room.find_children("*", "CanvasGroup", false, false):
		_paste_ghost(panel, ghost, origin)
	var body := _blank()
	var visual := player.visual
	for layer: String in visual.clip.draw_order(visual.frame):
		var sheet := visual.layer_skin(layer).sheet_for(visual.clip.clip_name)
		if sheet:
			var cell := _cell_image(sheet, sheet.region(visual.clip.cell_of(visual.frame)))
			body.blend_rect(cell, Rect2i(Vector2i.ZERO, cell.get_size()), sheet.cell.position + body.get_size() / 2)
	_paste(panel, body, origin, player.facing)
	var dust := effects.dust.pixels()
	for rect: Rect2 in dust:
		_blend(panel, Rect2(origin + (rect.position - player.global_position) * ZOOM, rect.size * ZOOM), dust[rect])
	var trail := effects.trail.pixels()
	for cell: Vector2i in trail:
		var x := cell.x if effects.trail.scale.x > 0.0 else -cell.x - 1
		_blend(panel, Rect2(origin + Vector2(x, cell.y) * ZOOM, Vector2(ZOOM, ZOOM)), trail[cell])
	return panel


func _blank() -> Image:
	return Image.create_empty(900, 900, false, Image.FORMAT_RGBA8)


func _paste(panel: Image, body: Image, origin: Vector2, facing: float) -> void:
	if facing < 0.0:
		body.flip_x()
	panel.blend_rect(body, Rect2i(Vector2i.ZERO, body.get_size()), Vector2i(origin) - body.get_size() / 2)


func _paste_ghost(panel: Image, ghost: CanvasGroup, origin: Vector2) -> void:
	var body := _blank()
	for sprite: Sprite2D in ghost.get_children():
		if sprite.visible:
			var image := Image.load_from_file(ProjectSettings.globalize_path(sprite.texture.resource_path))
			image.convert(Image.FORMAT_RGBA8)
			body.blend_rect(image, Rect2i(sprite.region_rect), Vector2i(sprite.position) + body.get_size() / 2)
	for y in body.get_height():
		for x in body.get_width():
			if body.get_pixel(x, y).a > 0.0:
				body.set_pixel(x, y, Color(1.0, 0.7, 0.35, ghost.self_modulate.a))
	_paste(panel, body, origin + (ghost.global_position - player.global_position) * ZOOM, signf(ghost.scale.x))


func _blend(panel: Image, rect: Rect2, color: Color) -> void:
	var stamp := Image.create_empty(roundi(rect.size.x), roundi(rect.size.y), false, Image.FORMAT_RGBA8)
	stamp.fill(color)
	panel.blend_rect(stamp, Rect2i(Vector2i.ZERO, stamp.get_size()), Vector2i(rect.position.round()))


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
