extends Node
## Ana oyunu menüden başlatıp karakterle baştan sona yürütür (pencere açmaz).
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır (APPDATA başka yere gösterilir);
## kayıt dosyası bulursa hiçbir şeye dokunmadan çıkar.
## godot --headless --fixed-fps 60 --path . res://tools/check_main_game.tscn [-- önizleme.png]

const Snapshot := preload("res://tools/player_snapshot.gd")
const ZOOM := 4                          ## 1080p ekrandaki gerçek boy
const VIEW := Vector2(320, 180)          ## Önizlemede görünen alan (birim)
const COLUMNS := 2

class Late extends Node:
	signal done
	func _process(_delta: float) -> void:
		done.emit()

var game: GameWorld
var player: Player
var late := Late.new()
var panels: Array[Image] = []
var seen: Dictionary[StringName, bool] = {}
var failed := 0
var passed := 0


func _ready() -> void:
	if FileAccess.file_exists(Meta.PATH):
		print("DURDU: burada bir kayıt var (", OS.get_user_data_dir(), "). Ayrı kullanıcı klasörüyle çalıştır.")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	seed(7)
	late.process_priority = 1000
	late.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(late)
	reparent(get_tree().root)           # sahne değişince betik silinmesin
	get_tree().current_scene = null
	await _start_from_menu("ilk giris")
	await _check_dialog()
	_check_look()
	await _check_moves()
	await _check_rebind()
	await _check_room_exit()
	await _check_fight()
	await _check_hurt()
	await _check_soothe()
	await _check_death()
	await _check_hearth()
	await _check_all_rooms()
	await _check_menu_and_back()
	var args := OS.get_cmdline_user_args()
	if args:
		_save_preview(args[0])
	print("gorulen hareketler: ", seen.keys())
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


# ---------------- Yardımcılar ----------------

func _check(label: String, ok: bool, value: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("%s  %s  %s" % ["ok   " if ok else "KALDI", label, value])


func _frames(count: int) -> void:
	for i in count:
		await late.done
		if is_instance_valid(player) and player.visual:
			seen[player.visual.clip.clip_name] = true


func _until(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await _frames(1)
	return condition.call()


func _release() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack", &"soothe"]:
		Input.action_release(action)


func _tap(action: StringName, frames: int = 2) -> void:
	Input.action_press(action)
	await _frames(frames)
	Input.action_release(action)


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(2)


func _clip() -> StringName:
	return player.visual.clip.clip_name


func _overlay() -> float:
	var value: Variant = ((player.visual.get_node("Body") as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"overlay_amount")
	return 0.0 if value == null else value


func _effects() -> PlayerEffects:
	return player.get_node("Effects") as PlayerEffects


func _enemies() -> Array[Enemy]:
	var alive: Array[Enemy] = []
	for item: Variant in game._room_enemies:
		if is_instance_valid(item) and not (item as Enemy).dead:
			alive.append(item as Enemy)
	return alive


func _wolf() -> MistWolf:
	for enemy: Enemy in _enemies():
		if enemy is MistWolf:
			return enemy as MistWolf
	return null


func _go_to_room(index: int) -> void:
	while game.current_index != index:
		game._go_next()
		await _frames(5)
	await _until(func() -> bool: return not get_tree().paused, 5)
	await _frames(30)


## Diyalog ve seçim ekranlarını tuşla geçer
func _skip_menus() -> void:
	for i in 60:
		if not get_tree().paused:
			return
		await _key(KEY_ENTER)
		await _frames(4)


# ---------------- Adımlar ----------------

func _start_from_menu(label: String) -> void:
	if get_tree().current_scene == null:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await _until(func() -> bool: return get_tree().current_scene is MainMenu, 30)
	await _key(KEY_ENTER)
	await _until(func() -> bool: return get_tree().current_scene is GameWorld, 60)
	game = get_tree().current_scene as GameWorld
	_check("%s: menuden oyuna girilir" % label, game != null)
	player = game.player
	await _frames(5)
	_check("%s: karakter gorunur, kutu gizli" % label, player.visual != null and player.visual.is_visible_in_tree()
			and not player._body.visible and not player._eye.visible)


func _check_dialog() -> void:
	_check("acilis diyalogu oyunu durdurur, karakter ekranda kalir", get_tree().paused and player.visible)
	await _skip_menus()
	_check("diyalog kapaninca oyun surer", not get_tree().paused)
	await _frames(30)


## Boy, ayak ve kutuların görsele göre yeri (birim)
func _check_look() -> void:
	var used := Snapshot.body_image(player).get_used_rect()
	@warning_ignore("integer_division")
	var foot := Snapshot.CANVAS / 2
	var scale := player.visual.global_scale.y * player.visual.pixel_scale
	var height := used.size.y * scale
	var sole := (used.end.y - foot) * scale
	_check("boy: 1080p ekranda ~147 piksel (beklemede nefesle 148-152)", absf(height * 4.0 - 149.5) < 3.0, "%.1f birim, %.0f piksel" % [height, height * 4.0])
	_check("ayak tabani zeminde", absf(sole) <= 0.5, "%.2f birim" % sole)
	_check("kamera yaklastirilmamis, oda olcegi 1", player.camera.zoom == Vector2.ONE and game._level_root.global_scale == Vector2.ONE)
	print("       duran karakter x %.1f..%.1f, y %.1f..%.1f; govde kutusu 14x30, hasar kutusu 12x28" % [(used.position.x - foot) * scale,
			(used.end.x - foot) * scale, (used.position.y - foot) * scale, sole])
	_snap()


func _check_moves() -> void:
	_check("dururken bekleme", _clip() == &"idle", _clip())
	Input.action_press(&"move_right")
	await _frames(25)
	_check("kosu", _clip() == &"run", _clip())
	await _tap(&"jump", 12)
	_check("kosarken ziplama", _clip() == &"jump_rise", _clip())
	Input.action_release(&"move_right")
	await _until(func() -> bool: return _clip() == &"jump_fall", 60)
	_check("dusme", _clip() == &"jump_fall", _clip())
	await _frames(60)
	await _tap(&"jump", 25)                          # yerinde tam zıplama (basamağa kısa düşüşte çömelme yok)
	await _until(func() -> bool: return _clip() == &"jump_land", 60)
	_check("inis ve tozu", _clip() == &"jump_land" and _effects().dust._grains.size() > 0, _clip())
	await _frames(40)
	_tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH, 10)
	await _frames(5)
	_check("dash durusu, cizgileri", _clip() == &"dash" and _effects().speed_lines.is_playing(), _clip())
	await _frames(60)
	Input.action_press(&"attack")
	await _until(func() -> bool: return _clip() == &"heavy_windup", 40)
	var charged := _clip() == &"heavy_windup"
	await _until(func() -> bool: return _clip() == &"heavy" and player.combat.phase == PlayerCombat.Phase.ACTIVE, 40)
	Input.action_release(&"attack")
	_check("basili tutunca agir vurus ve izi", charged and _clip() == &"heavy" and _effects().trail._index == PlayerEffects.HEAVY_ARC, _clip())
	await _frames(60)
	await _tap(&"jump", 14)
	await _tap(&"attack", 3)
	_check("havada vurus", _clip() == &"air_attack", _clip())
	await _frames(60)
	await _tap(&"jump", 18)
	Input.action_press(&"move_down")
	await _tap(&"attack", 3)
	Input.action_release(&"move_down")
	_check("asagi vurus", _clip() == &"plunge" and player.state == Player.State.PLUNGE, _clip())
	await _until(player.is_on_floor, 60)
	await _frames(1)
	_check("yere carpis ve tozu", _clip() == &"plunge_land" and _effects().dust._grains.size() > 0, _clip())
	await _frames(60)


## Ayarlar ekranındaki "Aşağı" satırı: yeni tuş çalışır, eskisi bırakılır, varsayılana dönülür
func _check_rebind() -> void:
	var panel := SettingsPanel.new()
	panel.tab = SettingsPanel.TABS.find("Kontroller")
	panel.visible = false                            # başsız kipte tuş adı okunamaz, çizmesin
	game.add_child(panel)
	var rows := panel._rows()
	var index := -1
	for i in rows.size():
		if rows[i].id == &"move_down":
			index = i
	_check("ayarlarda Asagi satiri var", index >= 0 and Settings.primary_key(&"move_down") == KEY_S, index)
	_check("satirlar ipucu yazisina binmez", SettingsPanel.ROW_Y + (rows.size() - 1) * SettingsPanel.ROW_H <= 226.0, rows.size())
	panel._activate(rows[index])
	await _key(KEY_X)
	_check("Asagi yeni tusa atanir", Settings.primary_key(&"move_down") == KEY_X and panel._capturing == &"")
	panel.queue_free()
	await _frames(30)
	_check("yeni tusla asagi vurus", await _plunges_with(KEY_X))
	_check("eski tus artik asagi degil", not await _plunges_with(KEY_S))
	_check("ok tusu yedek kalir", await _plunges_with(KEY_DOWN))
	Settings.reset_keys()
	_check("varsayilana donulur", await _plunges_with(KEY_S))


func _plunges_with(code: Key) -> bool:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	await _tap(&"jump", 18)
	Input.parse_input_event(event)
	await _tap(&"attack", 3)
	var plunged := player.state == Player.State.PLUNGE
	event = event.duplicate() as InputEventKey
	event.pressed = false
	Input.parse_input_event(event)
	await _frames(70)
	return plunged


## Koşarak çıkışa girer: yeni odada eski efekt ya da sahte "duruş" tozu kalmamalı
func _check_room_exit() -> void:
	var exit: RoomExit = null
	for node: Node in game._level_root.get_children():
		if node is RoomExit:
			exit = node as RoomExit
	var before := game.current_index
	player.global_position = exit.global_position + Vector2(-70, 0)
	await _frames(10)
	Input.action_press(&"move_right")
	await _until(func() -> bool: return game.current_index != before, 120)
	Input.action_release(&"move_right")
	_check("cikistan sonraki odaya gecilir", game.current_index != before, game.loader.level_id(game.current_index))
	var leftovers := 0
	for i in 12:
		leftovers += _effects().dust._grains.size() + int(_effects().speed_lines.is_playing()) + int(_effects().trail.is_playing())
		await _frames(1)
	_check("yeni odada eski oda efekti ya da sahte toz yok", leftovers == 0, leftovers)
	_check("yeni odada karakter cizilir", player.visual.is_visible_in_tree() and game.get_child(0) == game._level_root)
	await _frames(20)


func _check_fight() -> void:
	await _until(func() -> bool: return _wolf() != null, 5)
	var wolf := _wolf()
	var id := wolf.entity_iid
	var landed := [0]
	var count := func(_step: AttackStep) -> void: landed[0] += 1
	player.combat.hit_landed.connect(count)
	var trails := {}
	var snapped := false
	for frame in 600:
		if not is_instance_valid(wolf) or wolf.dead:
			break
		player._iframe_timer = 0.05                 # dövüş sınaması hasarla bölünmesin
		var gap := wolf.global_position.x - player.global_position.x
		if absf(gap) > 26.0 and player.state == Player.State.MOVE:
			player.global_position.x = wolf.global_position.x - 22.0 * signf(gap)
			player.facing = signf(gap)
		if frame % 10 == 0:
			_tap(&"attack")
		if _effects().trail.is_playing():
			trails[_effects().trail._index] = true
			if _effects().trail._index > 0 and landed[0] > 0 and not snapped and absf(wolf.global_position.x - player.global_position.x) < 60.0:
				snapped = true
				player.visible = true
				_snap()
		await _frames(1)
	_release()
	player.combat.hit_landed.disconnect(count)
	_check("kurt kombo ile oldurulur", game.killed_iids.has(id), "%d isabet" % landed[0])
	_check("uc vurusun izi de cikar", trails.size() == 3, trails.keys())
	await _frames(60)


func _check_hurt() -> void:
	game.load_level(game.current_index)
	if _wolf() == null:
		await _go_to_room(game.main_order[2])
	await _frames(10)
	var wolf := _wolf()
	player._iframe_timer = 0.0
	player.global_position = wolf.global_position + Vector2(-70, -2)
	var hp := player.health.hp
	await _until(func() -> bool: return player.health.hp < hp, 240)
	_check("kurt isirir: can azalir, hasar durumu", player.health.hp == hp - 1 and player.state == Player.State.HURT, player.health.hp)
	_check("karakter kizarir", _overlay() > 0.3, _overlay())
	await _frames(4)
	_snap()
	var clips := {}
	var blinks := 0
	var stunned_hidden := 0
	var last := player.visible
	for i in 60:
		if player.state == Player.State.HURT:
			clips[_clip()] = true
			stunned_hidden += int(not player.visible)
		blinks += int(player.visible != last)
		last = player.visible
		await _frames(1)
	_check("sersemlerken karakter hep gorunur", stunned_hidden == 0, stunned_hidden)
	_check("hasar sirasinda yalniz darbe hareketi", clips.keys() == [&"hurt"], clips.keys())
	_check("yanip soner, sonra gorunur kalir", blinks >= 6 and player.visible, blinks)
	_check("kizarma soner", _overlay() == 0.0, _overlay())


func _check_soothe() -> void:
	game._defeat_room_enemies()
	player.state = Player.State.MOVE
	player.add_sparks(10)
	player.corruption.set_value(90)
	await _frames(40)
	var tint: Color = ((player.visual.get_node("Body") as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"tint")
	_check("yogun Kara Iz'de karakter morarir", tint == Player.DENSE_TINT, tint)
	var before := player.corruption.value
	_tap(&"soothe")
	await _until(func() -> bool: return player.state == Player.State.SOOTHE, 10)
	await _frames(5)
	_check("yatistirma: Kara Iz duser, bekleme durusu", player.corruption.value < before and _clip() == &"idle", [before, player.corruption.value, _clip()])
	_snap()
	await _frames(40)
	_check("yatistirmadan sonra oyun surer", player.state == Player.State.MOVE)
	player.corruption.set_value(0)
	await _frames(2)


func _check_death() -> void:
	var run := Meta.run_count
	player._iframe_timer = 0.0
	player.take_damage(player.health.hp, player.global_position.x + 20.0)
	_check("olum durumu", player.state == Player.State.DEAD)
	var clips := {}
	await _until(func() -> bool:
		clips[_clip()] = true
		return _clip() == &"death" and player.visual.frame == player.visual.clip.frame_count() - 1, 100)
	_check("olum hareketi yeni kosudan once biter", _clip() == &"death" and player.visual.frame == player.visual.clip.frame_count() - 1 and Meta.run_count == run, clips.keys())
	_snap()
	await _until(func() -> bool:
		clips[_clip()] = true
		return Meta.run_count > run, 120)
	_check("olunce kosu bastan baslar", Meta.run_count == run + 1 and game.current_index == game.main_order[0], Meta.run_count)
	await _frames(70)
	_check("yeniden dogan karakter saglam: can dolu, renk temiz, bekleme", player.health.is_full() and _overlay() == 0.0
			and player.visible and player.state == Player.State.MOVE and _clip() == &"idle", [player.health.hp, _overlay(), _clip()])


func _check_hearth() -> void:
	var hearth := game._level_root.find_children("*", "Hearth", false, false)[0] as Hearth
	player.global_position = hearth.global_position + Vector2(-12, 0)
	player.health.set_hp(2)
	await _frames(10)
	await _key(KEY_E)
	_check("Ocak: can dolar, karakter isinir", player.health.is_full() and hearth.is_lit, player.health.hp)
	await _skip_menus()
	await _frames(40)
	_check("Totem seciminden sonra renk temiz", _overlay() == 0.0 and not get_tree().paused, _overlay())


func _check_all_rooms() -> void:
	for index: int in game.main_order:
		await _go_to_room(index)
		await _skip_menus()
		if game.loader.level_id(index) == "Room3_SealStone":
			await _check_climb()
		_check("oda %s: karakter cizilir, yerde durur" % game.loader.level_id(index), player.visual.is_visible_in_tree() and player.is_on_floor(), _clip())
	var boss := game._room_boss
	player._iframe_timer = 1.0
	player.global_position = boss.global_position + Vector2(-70, 0)
	await _frames(20)
	await _skip_menus()
	await _frames(20)
	player.facing = 1.0
	player.visible = true
	_snap()
	_check("boss odasi: diyalog gecilir, oyun surer", not get_tree().paused and is_instance_valid(boss))


## Odanın 32 birimlik bloğuna (sol yüzü x 432, üstü y 208) zıplanır, asılınmaz. Odalarda daha yüksek duvar yok:
## asılma, geçici bir duvarla sınanır
func _check_climb() -> void:
	game._defeat_room_enemies()
	player._iframe_timer = 8.0
	var hung := await _leap_right(424.0)
	_check("odadaki alcak bloga ziplanir, asilinmaz", not hung and player.is_on_floor() and absf(player.global_position.y - 208.0) < 0.2, player.global_position)
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(48, 90)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector2(384, 195)
	game.add_child(wall)
	hung = await _leap_right(352.0)
	_check("yuksek duvara asilip cikar", hung and player.is_on_floor() and absf(player.global_position.y - 150.0) < 0.2, player.global_position)
	wall.free()
	player._iframe_timer = 0.0
	await _frames(60)


## Duvara dayalı tam zıplar; yolda asıldıysa true
func _leap_right(x: float) -> bool:
	player.global_position = Vector2(x, 240)
	player.velocity = Vector2.ZERO
	await _frames(10)
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	var hung := await _until(func() -> bool: return player.state == Player.State.CLIMB, 30)
	if hung:
		await _frames(5)
		player.visible = true
		_snap()
	Input.action_release(&"jump")
	Input.action_release(&"move_right")
	await _until(func() -> bool: return player.state != Player.State.CLIMB, 30)
	await _frames(20)
	return hung


func _check_menu_and_back() -> void:
	await _until(func() -> bool: return not get_tree().paused, 5)
	await _key(KEY_ESCAPE)
	_check("duraklatma", get_tree().paused)
	await _key(KEY_S)
	await _key(KEY_S)
	await _key(KEY_ENTER)
	await _key(KEY_W)
	await _key(KEY_ENTER)
	await _until(func() -> bool: return get_tree().current_scene is MainMenu, 60)
	_check("ana menuye donulur", get_tree().current_scene is MainMenu)
	player = null
	await _start_from_menu("ikinci giris")


# ---------------- Önizleme ----------------

## Kameranın gördüğü yerden, oyuncuyu içine alan bir kesit (renkli kutular + karakter; yazılar ve HUD çizilmez)
func _snap() -> void:
	var camera := player.camera.get_screen_center_position() - Vector2(240, 135)
	var corner := Vector2(clampf(player.global_position.x - VIEW.x / 2.0, camera.x, camera.x + 480.0 - VIEW.x), camera.y + 270.0 - VIEW.y)
	var panel := Image.create_empty(int(VIEW.x) * ZOOM, int(VIEW.y) * ZOOM, false, Image.FORMAT_RGBA8)
	_paint_boxes(panel, game._level_root, corner, 1.0)
	Snapshot.paint(panel, player, (player.global_position - corner) * ZOOM, ZOOM)
	for node: Node in game.get_children():
		if node is ColorRect:                        # can ve yatıştırma zerreleri
			_paint_boxes(panel, node, corner, 1.0)
	panels.append(panel)


func _paint_boxes(panel: Image, node: Node, corner: Vector2, alpha: float) -> void:
	var item := node as CanvasItem
	if item:
		if not item.visible:
			return
		alpha *= item.modulate.a
		var rect := item as ColorRect
		if rect:
			var area := rect.get_global_rect()
			var color := rect.color * Color(rect.modulate, 1.0)
			Snapshot.blend(panel, Rect2((area.position - corner) * ZOOM, area.size * ZOOM), Color(color, rect.color.a * alpha))
	for child: Node in node.get_children():
		_paint_boxes(panel, child, corner, alpha)


func _save_preview(path: String) -> void:
	var size := panels[0].get_size() + Vector2i(8, 8)
	@warning_ignore("integer_division")
	var sheet := Image.create_empty(size.x * COLUMNS, size.y * ((panels.size() + COLUMNS - 1) / COLUMNS), false, Image.FORMAT_RGBA8)
	for i in panels.size():
		@warning_ignore("integer_division")
		sheet.blit_rect(panels[i], Rect2i(Vector2i.ZERO, panels[i].get_size()), Vector2i(i % COLUMNS, i / COLUMNS) * size)
	sheet.save_png(path)
	print("onizleme: ", path, " ", sheet.get_size(), " ", panels.size(), " kare")
