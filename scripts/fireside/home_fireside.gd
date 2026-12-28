class_name HomeFireside
extends Node2D
## Ev ocağı, kutularla (çizim sonra): oyun açılınca ve ölünce burada, ateşin yanında, dolu canla uyanılır.
## Solda kalıcı işler (Damga taşları, örs), ortada ateş, sağda iniş: karanlığa yürüyen ya da dash atan koşuya çıkar.
## Menü yok; seçimler kılıçla (Fireside). Buraya düşman gelmez. Totem ve silah seçimi daha yok.

signal left                                  ## Karanlığa girildi; koşunun sahnesi açılıyor

const SKY: Array[Color] = [Color(0.33, 0.24, 0.33), Color(0.5, 0.31, 0.34), Color(0.71, 0.42, 0.33), Color(0.89, 0.58, 0.34), Color(0.97, 0.74, 0.42)]
const HILL := Color(0.42, 0.29, 0.31)
const HOUSE := Color(0.27, 0.2, 0.22)
const GROUND := Color(0.31, 0.25, 0.23)
const GROUND_TOP := Color(0.6, 0.47, 0.34)
const NIGHT := Color(0.09, 0.07, 0.1)
const INK := Color(0.13, 0.11, 0.12)
const PAPER := Color(1.0, 0.95, 0.86)
const NIGHT_STEPS := 6                       ## Karanlığın koyulaşma basamağı
const FONT_SIZE := 8

@export var player_scene: PackedScene
@export_file("*.tscn") var run_scene: String = "res://scenes/trial/loop_steppe.tscn"
@export_file("*.tscn") var main_menu_scene: String = "res://scenes/main_menu.tscn"
@export var max_hp: int = 5                  ## Koşuya inilen can; denemedekiyle aynı (SteppeTrial.max_hp)
@export var room: Vector2i = Vector2i(480, 270)
@export var floor_y: float = 240.0
@export var wake_x: float = 264.0            ## Uyanılan kül: ateşin sağı, yazısının çıkmadığı kadar uzağı
@export var light_edge: float = 408.0        ## Işığın bittiği yer
@export var exit_x: float = 440.0            ## Buraya varan koşuya çıkar
@export var exit_line: String = "Karanlığa gir: iniş"

var player: Player
var is_leaving: bool = false

@onready var fireside: Fireside = $Fireside
@onready var slots: DamgaSlots = $Damga
@onready var tweaks: TrialTweaks = $Tweaks
@onready var fade: ScreenFade = $ScreenFade
@onready var _night: Node2D = $Night


func _ready() -> void:
	player = player_scene.instantiate() as Player
	add_child(player)
	move_child(player, _night.get_index())       # karanlık oyuncunun önünde çizilir
	player.set_camera_limits(room)
	tweaks.setup(player)
	tweaks.enter(null, null)
	player.begin_run(max_hp, 0)
	player.place_at(Vector2(wake_x, floor_y))
	slots.player = player
	fireside.setup(player, slots)
	_night.draw.connect(_draw_night)
	Events.run_abandon_requested.connect(_abandon)
	fade.cover_then_reveal()


func _physics_process(_delta: float) -> void:
	if not is_leaving and player.global_position.x >= exit_x:
		leave()


## Koşuya çıkış: ekran kararır, koşunun sahnesi açılır
func leave() -> void:
	is_leaving = true
	left.emit()
	fade.cover_then_reveal()
	get_tree().change_scene_to_file.call_deferred(run_scene)


func _abandon(to_main_menu: bool) -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	if to_main_menu:
		get_tree().change_scene_to_file(main_menu_scene)
	else:
		get_tree().quit()


func _draw() -> void:
	var band := floor_y / SKY.size()
	for index: int in SKY.size():
		draw_rect(Rect2(0.0, index * band, room.x, band + 1.0), SKY[index])
	draw_rect(Rect2(60.0, floor_y - 58.0, 150.0, 58.0), HILL)
	draw_rect(Rect2(250.0, floor_y - 84.0, 120.0, 84.0), HILL)
	draw_rect(Rect2(318.0, floor_y - 112.0, 40.0, 30.0), HILL)
	draw_rect(Rect2(0.0, floor_y - 62.0, 22.0, 62.0), HOUSE)
	draw_rect(Rect2(22.0, floor_y - 40.0, 14.0, 40.0), HOUSE)
	draw_rect(Rect2(0.0, floor_y, room.x, room.y - floor_y), GROUND)
	draw_rect(Rect2(0.0, floor_y, room.x, 2.0), GROUND_TOP)


## Sağdaki karanlık: ışığın kenarından ekranın sonuna koyulaşır, oyuncunun önünde çizilir
func _draw_night() -> void:
	var width := (room.x - light_edge) / NIGHT_STEPS
	for index: int in NIGHT_STEPS:
		_night.draw_rect(Rect2(light_edge + index * width, 0.0, width + 1.0, room.y), Color(NIGHT, (index + 1.0) / NIGHT_STEPS))
	var font := ThemeDB.fallback_font
	var at := Vector2(light_edge - 170.0, floor_y - 52.0)
	_night.draw_string_outline(font, at, exit_line, HORIZONTAL_ALIGNMENT_RIGHT, 160.0, FONT_SIZE, 3, INK)
	_night.draw_string(font, at, exit_line, HORIZONTAL_ALIGNMENT_RIGHT, 160.0, FONT_SIZE, PAPER)
