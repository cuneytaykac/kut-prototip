class_name SteppeTrial
extends Node2D
## Kül Bozkırı denemesi: odaları sırayla kurar, dövüşünü başlatır, çıkıştan sıradakine geçer (dövüş bitmeden de); son odadan sonra başa döner.
## Zincir (chain) verilirse sıra onundur: odalar duraklardan tohumla seçilir; verilmezse dosyadaki sırayla gelir.
## Ölünce aynı oda hemen baştan, can dolu. R ilk odaya döner. Oda değişince can dolmaz.
## Güç ve tempo seçilebilir (TrialSwitch); değişince oda baştan kurulur.
## Kayda (Meta) hiçbir şey yazmaz.

signal room_changed(index: int)
signal choice_changed

const NO_LOOK_COLOR := Color(0.16, 0.18, 0.24, 1)

@export var player_scene: PackedScene
@export var max_hp: int = 5
@export var restart_delay: float = 0.3                     ## Ölümden odanın başına (sn)
@export var fights: Dictionary[String, RoomFightPlan] = {} ## LDtk oda adı → dövüşü
@export var tempos: Array[FightTempo] = []
@export var powers: Array[FightPower] = []                 ## Oyuncunun gücü ve düşmanların canı; ilki açılıştaki
@export var sturdy_powers: Array[FightPower] = []          ## "Yeni can" denemesi: powers ile aynı sırada; eksik olan güç olduğu gibi kalır
@export var entrance: PackedScene                          ## Dalgaların gelişi
@export var smash_scene: PackedScene                       ## Kırıp parçalama ve tepki veren ot (SmashRoom); boşsa hiçbiri yoktur
@export var wall_hold: WallHoldSettings                    ## Duvara tutunma ve karşıya kopuş; boşsa yoktur
@export var safe_climb: bool = false                       ## Asılıp çıkarken darbe işlemez (LedgeClimbSettings.is_safe)
@export var chain: RunChain                                 ## Koşunun oda zinciri; boşsa odalar dosyadaki sırayla

var player: Player
var fight: RoomFight
var current_index: int = -1
var tempo_index: int = 0
var power_index: int = 0
var is_sturdy: bool = false                                ## Düşman canı denemesi açık (HealthSwitch)
var smash: SmashRoom
var _room: Node2D
var _view: FloorCamera
var _changing: bool = false

@onready var loader: LdtkLevelLoader = $LevelLoader
@onready var tweaks: TrialTweaks = $Tweaks
@onready var fade: ScreenFade = $ScreenFade


func _ready() -> void:
	if not loader.load_project():
		return
	if chain:
		chain.setup(self)
	player = player_scene.instantiate() as Player
	player.respawn_delay = restart_delay
	add_child(player)
	_view = FloorCamera.on(player)
	if wall_hold:
		PlayerWallHold.on(player, wall_hold)
	if safe_climb:
		player.climb.settings = player.climb.settings.duplicate() as LedgeClimbSettings
		player.climb.settings.is_safe = true
	tweaks.setup(player)
	player.begin_run(max_hp, 0)
	player.died.connect(retry)
	loader.player_start_found.connect(player.place_at)
	loader.exit_reached.connect(_on_exit_reached)
	new_seed()
	load_room(first_room())


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_R:
		restart.call_deferred()


## Yeni koşu: sıçrama nesneleri yeniden seçilir, tuş işaretleri yeniden öğretir. Ölünce (retry) ikisi de olduğu gibi kalır
func restart() -> void:
	new_seed()
	(player.get_node(^"KeySigns") as KeySigns).start_over()
	_start_over(first_room())


## Yeni koşunun zarı: sıçrama nesneleri ve zincir varsa odaların dizilişi yeniden seçilir
func new_seed() -> void:
	loader.run_seed = _draw_seed()
	if chain:
		chain.deal(loader.run_seed)


func first_room() -> int:
	return chain.first() if chain else 0


func last_room() -> int:
	return chain.last() if chain else loader.level_count() - 1


## Çıkıştan geçince açılacak oda; son odadan sonra ilk oda
func next_room() -> int:
	return chain.after(current_index) if chain else (current_index + 1) % loader.level_count()


## Aynı oda baştan
func retry() -> void:
	_start_over(current_index)


func tempo_title() -> String:
	return tempos[tempo_index].title


func power_title() -> String:
	return powers[power_index].title


## Odadaki düşmanların canını ve vuruşun çarpanını veren güç
func fight_power() -> FightPower:
	return sturdy_powers[power_index] if is_sturdy and power_index < sturdy_powers.size() else powers[power_index]


func next_tempo() -> void:
	tempo_index = (tempo_index + 1) % tempos.size()
	choice_changed.emit()
	retry()


func next_power() -> void:
	power_index = (power_index + 1) % powers.size()
	choice_changed.emit()
	retry()


func load_room(index: int) -> void:
	current_index = index
	if _room:
		_room.queue_free()
	_room = Node2D.new()
	_room.name = loader.level_id(index)
	add_child(_room)
	move_child(_room, 0)                     # oyuncunun arkasında çizilsin
	var size := loader.build(index, _room, {}, NO_LOOK_COLOR)
	if loader.shadows:
		loader.shadows.player = player
	player.set_camera_limits(size)
	_view.is_tall = size.y >= Backdrop.VIEW.y + LdtkLevelLoader.GRID
	_view.ground = RoomGround.read(loader.levels[index])
	if player.wall_hold:
		player.wall_hold.edges = RockFace.edges_of(size.x)
	player.on_room_entered()
	fight = null
	if fights.has(loader.level_id(index)):
		fight = RoomFight.new()
		_room.add_child(fight)
		fight.setup(player, fights[loader.level_id(index)], tempos[tempo_index], fight_power(), entrance, size.x)
	if smash_scene:
		smash = smash_scene.instantiate() as SmashRoom
		_room.add_child(smash)
		smash.setup(player, _room, loader, index)
		if fight:
			fight.startled.connect(smash.watch.kick_up)
			fight.trod.connect(smash.watch.tread)
			fight.landed.connect(smash.watch.crush)
			fight.loosed.connect(smash.watch.follow_arrow)
	tweaks.enter(fight, smash)
	room_changed.emit(index)


## Kendi zarı: oyunun rastgeleliğini kaydırmaz
func _draw_seed() -> int:
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	return dice.randi()


func _start_over(index: int) -> void:
	fade.cover_then_reveal()
	player.begin_run(max_hp, 0)
	load_room(index)


func _on_exit_reached() -> void:
	if _changing:
		return
	_changing = true
	_go_next.call_deferred()


func _go_next() -> void:
	fade.cover_then_reveal()
	load_room(next_room())
	# Yeni odanın çıkışı aynı x'te olabilir: oyuncunun eski yerini görüp hemen tetiklenmesin (GameWorld ile aynı kural)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_changing = false
