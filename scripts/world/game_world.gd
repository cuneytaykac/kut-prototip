class_name GameWorld
extends Node2D
## Koşu yöneticisi (Parça 4.5) — oyunun kökü.
## Odaları LevelLoader'a kurdurur, koşuyu başlatır/bitirir, Ocak'ları ve kalıcı açılımları uygular.
## Alt sistemler: LevelLoader · Detour (Sapma Odası) · MenuController (Ocak menüsü, Totem seçimi) · ScreenFade · DevShortcuts
## Ölüm koşuyu bitirir → Oda 1'den yeni koşu. Kıvılcımların %25'i (Kor Avucu ile %40) taşınır.
## Kalıcı ilerleme Meta (user://meta.json), koşuya ait Totem'ler Loadout autoload'unda.

@export var player_scene: PackedScene
@export var room_titles: RoomTitles
@export var intro_dialog: DialogData      ## 4.10: ilk koşunun başında bir kez
@export var start_damgas: Array[Damga]    ## Baştan takılı Damgalar; bulma ve ocakta takma gelene dek
@export_file("*.tscn") var main_menu_scene: String = "res://scenes/main_menu.tscn"
@export var start_level: int = 0
@export var base_max_hp: int = 5
@export var hearth_cost: int = 5                          ## İlk Ocak ücretsiz, sonrakilerin harlama bedeli
@export_range(0.0, 1.0) var spark_keep_ratio: float = 0.25 ## Ölünce sönmeyen kıvılcım oranı

const BG_COLOR := Color(0.16, 0.18, 0.24, 1)
const DETOUR_BG := Color(0.13, 0.1, 0.18, 1)

var player: Player
var current_index: int = -1
var main_order: Array[int] = []      ## Ana yol odaları (LDtk sıra numaraları)
var lit_hearths: Dictionary = {}     ## oda sırası → true (yanmış Ocak'lar)
var killed_iids: Dictionary = {}     ## bu koşuda öldürülen varlıklar
var _level_root: Node2D
var _room_enemies: Array[Enemy] = []   ## Bu odada kurulan düşmanlar (geliştirme kısayolu için)
var _room_boss: ForestSpirit = null
var _changing: bool = false
var _start_totem_given: bool = false

@onready var loader: LdtkLevelLoader = $LevelLoader
@onready var detour: DetourController = $Detour
@onready var menus: MenuController = $MenuController
@onready var fade: ScreenFade = $ScreenFade
@onready var dev: DevShortcuts = $DevShortcuts
@onready var damga_slots: DamgaSlots = $Damga
@onready var tough_pack: ToughPack = $ToughPack


func _ready() -> void:
	if not loader.load_project():
		return
	main_order = detour.split_levels(loader)
	player = player_scene.instantiate() as Player
	add_child(player)
	detour.player = player
	damga_slots.player = player
	for damga: Damga in start_damgas:
		damga_slots.equip(damga)
	tough_pack.setup(player)
	player.died.connect(_on_player_died)
	loader.entity_spawned.connect(_on_entity_spawned)
	loader.player_start_found.connect(player.place_at)
	loader.exit_reached.connect(_on_exit_reached)
	detour.enter_requested.connect(func(index: int) -> void: load_level.call_deferred(index))
	detour.return_requested.connect(_on_detour_return)
	menus.unlock_purchased.connect(_on_unlock_purchased)
	dev.next_room_requested.connect(func() -> void: _go_next.call_deferred())
	dev.clear_room_requested.connect(_defeat_room_enemies)
	Events.enemy_killed.connect(_on_enemy_killed)
	Events.new_run_requested.connect(_on_new_run_requested)
	Events.run_abandon_requested.connect(_on_run_abandon_requested)
	_start_run()


# ---------------- Koşu ----------------

func _start_run() -> void:
	# Yeni koşu: önceki koşudan taşınan kıvılcımlarla başla
	Meta.run_count += 1
	Loadout.reset(_totem_slot_count())
	_apply_unlocks()
	player.begin_run(_max_hp(), Meta.carried_sparks)
	Meta.carried_sparks = 0
	Meta.save_data()
	detour.reset_run()
	killed_iids.clear()
	lit_hearths.clear()
	_start_totem_given = false
	load_level(main_order[start_level])
	Events.run_started.emit()
	if intro_dialog and not Meta.has_flag("intro_seen"):
		Meta.set_flag("intro_seen")
		Events.dialog_requested.emit.call_deferred(intro_dialog)
	print("Koşu #%d başladı (taşınan kıvılcım: %d, Kut Özü: %d)" % [Meta.run_count, player.spark_count(), Meta.kut_essence])


func _on_player_died() -> void:
	_end_run_and_carry()
	fade.cover_then_reveal()
	_start_run()


func _end_run_and_carry() -> void:
	# Koşu bitti: kıvılcımların çoğu söner, kalan kısım bir sonraki koşuya taşınır
	var kept := int(floor(player.spark_count() * spark_keep_ratio))
	print("Koşu sona erdi: %d kıvılcımdan %d tanesi taşındı" % [player.spark_count(), kept])
	Meta.carried_sparks = kept
	Meta.save_data()


func _on_run_abandon_requested(to_main_menu: bool) -> void:
	# Duraklatma menüsünden koşudan çıkış: ölüm gibi biter
	_end_run_and_carry()
	Engine.time_scale = 1.0
	get_tree().paused = false
	if to_main_menu:
		get_tree().change_scene_to_file(main_menu_scene)
	else:
		get_tree().quit()


func _on_new_run_requested() -> void:
	# Bölüm tamamlandı: başarılı koşuda kıvılcımların tamamı taşınır
	Meta.carried_sparks = player.spark_count()
	Meta.save_data()
	fade.cover_then_reveal()
	_start_run()


# ---------------- Odalar ----------------

func load_level(index: int) -> void:
	if index < 0 or index >= loader.level_count():
		return
	current_index = index
	detour.on_level_loading(index)
	_room_enemies.clear()
	_room_boss = null
	if _level_root:
		_level_root.queue_free()
	_level_root = Node2D.new()
	_level_root.name = "Level_%d" % index
	add_child(_level_root)
	move_child(_level_root, 0)  # oyuncunun arkasında çizilsin
	var size := loader.build(index, _level_root, killed_iids, DETOUR_BG if detour.in_detour else BG_COLOR)
	detour.on_level_built()
	player.set_camera_limits(size)
	player.on_room_entered()
	var id := loader.level_id(index)
	Events.room_entered.emit(id, _room_title(index))
	print("Oda yüklendi: ", id)


func _room_title(index: int) -> String:
	var name_text := room_titles.title_for(loader.level_id(index)) if room_titles else loader.level_id(index)
	var order := main_order.find(index)
	return name_text if order < 0 else "Oda %d · %s" % [order + 1, name_text]


func _on_exit_reached() -> void:
	if _changing:
		return
	_changing = true
	_go_next.call_deferred()


func _go_next() -> void:
	var i := main_order.find(current_index)
	if i >= 0 and i + 1 < main_order.size():
		load_level(main_order[i + 1])
	# Odaların çıkışları aynı x'te olabilir (ör. 952): yeni odanın çıkışı bir kare eski konumu görüp
	# hemen tetiklenmesin diye geçişten sonra iki fizik karesi beklenir.
	await get_tree().physics_frame
	await get_tree().physics_frame
	_changing = false


func _on_detour_return(level_index: int, pos: Vector2) -> void:
	await get_tree().process_frame
	load_level(level_index)
	player.place_at(pos)


func _on_enemy_killed(iid: String) -> void:
	if iid != "":
		killed_iids[iid] = true  # odaya dönünce dirilmesin


func _on_entity_spawned(entity_id: String, node: Node2D) -> void:
	match entity_id:
		"Hearth":
			var hearth := node as Hearth
			hearth.kindle_cost = 0 if lit_hearths.is_empty() else hearth_cost
			hearth.set_lit(lit_hearths.has(current_index))
			hearth.lit_up.connect(_on_hearth_lit)
			hearth.rested.connect(_on_hearth_used)
			hearth.menu_requested.connect(func(_h: Hearth) -> void: menus.open_hearth_menu())
		"DetourDoor":
			detour.register_door(node as DetourDoor, current_index)
		"DetourAltar":
			detour.register_altar(node as DetourAltar)
		"ForestSpirit":
			_room_boss = node as ForestSpirit
		_:
			var enemy := node as Enemy
			if enemy:
				_room_enemies.append(enemy)
				detour.register_enemy()


func _defeat_room_enemies() -> void:
	# Geliştirme: düşmanlar normal ölüm yolundan geçer (kıvılcım, Events.enemy_killed, Sunak sayacı).
	# Boss odasında Kara İz katmanını kırar (arındırma penceresi açılır).
	if is_instance_valid(_room_boss):
		_room_boss.break_layer_for_debug()
	for item: Variant in _room_enemies:
		if not is_instance_valid(item):
			continue  # daha önce öldü ve silindi
		var enemy := item as Enemy
		if not enemy.dead:
			enemy.take_hit(HitData.create(999, 1.0, 0.0, enemy.global_position.x))


# ---------------- Ocak ve kalıcı açılımlar ----------------

func _on_hearth_used(_h: Hearth) -> void:
	lit_hearths[current_index] = true


func _on_hearth_lit(h: Hearth) -> void:
	_on_hearth_used(h)
	# Koşunun ilk Ocak'ı harlanınca başlangıç Totemi seçilir
	if not _start_totem_given:
		_start_totem_given = true
		Events.totem_choice_requested.emit.call_deferred("Ocak harlandı · Bir Totem seç")


func _max_hp() -> int:
	return base_max_hp + int(Meta.is_unlocked("wide_vessel")) + int(Meta.is_unlocked("sturdy_vessel"))


func _totem_slot_count() -> int:
	return 2 + int(Meta.is_unlocked("third_slot")) + int(Meta.is_unlocked("fourth_slot"))


func _apply_unlocks() -> void:
	# Ocak ağacında açılan kalıcı düğümlerin etkileri
	player.has_last_breath = Meta.is_unlocked("last_breath")
	player.soothe_cost = 1 if Meta.is_unlocked("calm_breath") else 2
	spark_keep_ratio = 0.4 if Meta.is_unlocked("ember_palm") else 0.25
	hearth_cost = 3 if Meta.is_unlocked("pure_fire") else 5
	Loadout.set_slot_count(_totem_slot_count())


func _on_unlock_purchased(id: StringName) -> void:
	_apply_unlocks()
	player.set_max_hp(_max_hp())
	print("Ocak ağacı: '%s' açıldı (kalan Kut Özü: %d)" % [id, Meta.kut_essence])
