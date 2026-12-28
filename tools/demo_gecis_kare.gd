extends "res://tools/measure_road.gd"
## Geçiş sonrası göz denetimi: ana oyunun odalarını robot oynar (canı doldurulur), yeni baltalı her karede denetlenir (resmi var mı, eski
## resim mi gösteriyor, yürürken donuyor mu) ve her yeni hâlinin kırpılmış görüntüsü KUT_KARE klasörüne yazılır. Başsız koşarsa yalnız denetler.
## Ayrı kullanıcı klasörü ister. Satırlar: "KARE oda anahtar dosya", "KUSUR oda ne", "OZET oda ...".
## godot --fixed-fps 60 --path . res://tools/demo_gecis_kare.tscn -- <oda[@ilk] | cukur1 | cukur2> ...

const FIRST_MARK := "@ilk"
const PITS := {"cukur1": ["Steppe1_Fight", Vector2(232.0, 240.0)], "cukur2": ["Steppe2_TwoPaths", Vector2(384.0, 240.0)]}
const CROP := Vector2i(330, 270)              ## Kesilen parça (görüntü pikseli)
const STATES: Array[String] = ["IDLE", "WALK", "RAISE", "HOLD", "STRIKE", "STUCK", "PULL", "STAGGER", "CROUCH", "HOP", "TREAD"]
const FROZEN := 1.0                            ## Yürürken kare bu kadar değişmezse donmuş (sn)
const PLAY := 80.0                             ## Bir oda en çok bu kadar izlenir (sn)

var _folder := ""
var _level := ""
var _keys: Dictionary[String, bool] = {}
var _faults: Dictionary[String, bool] = {}
var _still: Dictionary[int, Array] = {}        ## düşman → [son kare, kaç saniyedir]
var _seen := 0


func _run() -> void:
	reparent(get_tree().root)
	get_tree().current_scene = null
	_folder = OS.get_environment("KUT_KARE")
	for name: String in OS.get_cmdline_user_args():
		await _watch_room(name)
	print("SONUC: %d kare, %d kusur" % [_keys.size(), _faults.size()])
	get_tree().quit()


func _watch_room(name: String) -> void:
	var pit: Array = PITS.get(name, [])
	_level = name.trim_suffix(FIRST_MARK) if pit.is_empty() else String(pit[0])
	seed(11)
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(SCENE)
	await _frames(2)
	while not get_tree().current_scene is SteppeTrial:
		await _frames(1)
	world = get_tree().current_scene as SteppeTrial
	await _frames(5)
	world.chain.passed.clear()
	world.chain.teaching = name.ends_with(FIRST_MARK)
	world.loader.run_seed = 11
	world.chain.deal(11)
	world.load_room.call_deferred(world.chain.level_named(_level))
	await _frames(3)
	var player := world.player
	var room := world.current_index
	if pit.is_empty():
		_set_robot(_level, "siradan", 11, false)
	else:
		player.place_at(pit[1])
	_still.clear()
	_seen = 0
	var started := _keys.size()
	var left := 0.0                            ## Dövüş bittikten sonra ölüm yığınları için
	for tick in int(PLAY * 60.0):
		await _frames(1)
		if not is_instance_valid(world) or not get_tree().current_scene is SteppeTrial or world.current_index != room:
			break
		player.health.fill()
		_inspect(name)
		if world.fight != null and world.fight.is_over:
			left += 1.0 / 60.0
			if left > 2.5:
				break
	if pit.is_empty():
		robot.let_go()
		robot.queue_free()
	await _frames(3)
	print("OZET %s: %d yeni baltali, %d yeni hal" % [name, _seen, _keys.size() - started])


func _inspect(name: String) -> void:
	var fight := world.fight
	if fight == null:
		return
	for node: Node in world.find_children("*", "CharacterBody2D", true, false):
		var foe := node as KormosYeni
		if foe == null:
			continue
		var id := foe.get_instance_id()
		if not _still.has(id):
			_still[id] = [-1, 0.0]
			_seen += 1
		var visual := foe.visual as KormosVisualYeni
		if foe.dead:
			var pile := visual.death
			if pile != null and pile.time < 0.3:
				_shot(name, "olum", foe)
			if pile != null and pile.time >= 1.0:           # yığın oturdu: zeminde mi, sığdı mı
				if absf(pile.body.position.y - pile.floor_y) > 1.5:
					_fault(name, "yigin havada %.0f birim" % (pile.floor_y - pile.body.position.y))
				if pile.support.y - pile.support.x < pile.extent.y - pile.extent.x - 0.5:
					_fault(name, "yigin dar yere sigmadi (%.0f/%.0f birim), x %.0f" % [pile.support.y - pile.support.x, pile.extent.y - pile.extent.x, foe.global_position.x])
				_shot(name, "yigin", foe)
			continue
		var shown: Array[Sprite2D] = []
		var pose := ""
		for figure: Node in visual.get_node(^"Figure").get_children():
			if figure is Node2D and figure != visual.eye and (figure as Node2D).visible:
				pose = figure.name
				for part: Node in figure.get_children():
					if part is Sprite2D and (part as Sprite2D).visible and (part as Sprite2D).texture != null:
						shown.append(part)
		if shown.is_empty() or not visual.is_visible_in_tree():
			_fault(name, "resim yok: %s" % STATES[foe.state])
			continue
		for sprite: Sprite2D in shown:
			var path := sprite.texture.resource_path
			if sprite.texture is AtlasTexture:
				path = (sprite.texture as AtlasTexture).atlas.resource_path
			if not path.contains("kormos_yeni"):
				_fault(name, "eski resim: %s %s %s" % [STATES[foe.state], pose, path])
		var body := foe.visual.walk_figure.get_node(^"Body") as Sprite2D
		if foe.state == Kormos.State.WALK and pose == "Walk" and absf(foe.velocity.x) > 5.0:
			var last: Array = _still[id]
			last[1] = last[1] + 1.0 / 60.0 if last[0] == body.frame else 0.0
			last[0] = body.frame
			if last[1] > FROZEN:
				_fault(name, "yururken donuk kare %d, hiz %.0f" % [body.frame, foe.velocity.x])
		var key := "%s-%s%s%s" % [STATES[foe.state], pose, "-kos" if visual.is_running else "", "-savunma" if foe.guard and foe.guard.in_stance() else ""]
		if fight.queue.attackers().has(foe) and foe.guard and foe.guard.in_stance():
			_fault(name, "savunan saldiri sirasinda")
		_shot(name, key, foe)


func _fault(name: String, what: String) -> void:
	if _faults.has(name + what):
		return
	_faults[name + what] = true
	print("KUSUR %s %s" % [name, what])


## O odada o hâl ilk kez görülünce düşmanın çevresini keser
func _shot(name: String, key: String, foe: KormosYeni) -> void:
	var full := "%s %s" % [name, key]
	if _keys.has(full):
		return
	var view := foe.get_viewport()
	var spot: Vector2 = foe.get_global_transform_with_canvas().origin
	if not view.get_visible_rect().grow(-6.0).has_point(spot + Vector2(0.0, -20.0)):
		return
	_keys[full] = true
	var file := "%s_%s.png" % [name.replace("@", "_"), key]
	print("KARE %s %s" % [full, file])
	if _folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	_save.call_deferred(view, spot, file)


func _save(view: Viewport, spot: Vector2, file: String) -> void:
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	var scale := image.get_width() / view.get_visible_rect().size.x
	var at := Vector2i(spot * scale) - Vector2i(CROP.x / 2, CROP.y - 45)
	at = at.clamp(Vector2i.ZERO, image.get_size() - CROP)
	image.get_region(Rect2i(at, CROP)).save_png(_folder.path_join(file))
