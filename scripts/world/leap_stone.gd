class_name LeapStone
extends Node2D
## Sıçrama nesnesi: gerilmiş ağaç ya da yay, ucunda al bez. Yanında dash'e basan oyuncuyu fırlatır (PlayerLeap).
## Hangisi olduğu yerine göre seçilir (RoomLook.leap); davranışı ikisinde aynıdır, beklemesi yoktur.
## Yakınındaki oyuncuya kendini tanıtır; oyuncu nesne aramaz.

signal used

const GROUP := &"leap_stones"

@export var settings: LeapSettings
@export var look: LeapLook

var _leap: PlayerLeap                        ## Yakındaki oyuncununki

@onready var cloth: LeapCloth = $Body/Cloth
@onready var body: LeapBody = $Body
@onready var _near: Area2D = $Near


func _ready() -> void:
	add_to_group(GROUP)
	body.dress(look)
	var box := RectangleShape2D.new()        # dash bir karede 7,5 birim gider: tutma alanından geniş ki kaçmasın
	box.size = Vector2(settings.reach * 4.0, settings.reach_up + settings.reach_down + 60.0)
	(_near.get_child(0) as CollisionShape2D).shape = box
	_near.position.y = (settings.reach_down - settings.reach_up) / 2.0
	_near.body_entered.connect(_on_body_entered)
	_near.body_exited.connect(_on_body_exited)
	tree_exiting.connect(_let_go)


func _physics_process(_delta: float) -> void:
	cloth.show_near(_leap != null and _leap.is_caught_by(self))


## Bu noktada başlayan ya da buradan geçen dash'i tutar mı
func reaches(foot: Vector2) -> bool:
	var off := foot - global_position
	return absf(off.x) <= settings.reach and off.y >= -settings.reach_up and off.y <= settings.reach_down


## towards: oyuncunun fırladığı yön
func use(towards: float) -> void:
	body.kick(towards, settings)
	cloth.fling()
	used.emit()


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player:
		_leap = PlayerLeap.of(player)
		_leap.come_near(self)


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_let_go()


func _let_go() -> void:
	if is_instance_valid(_leap):
		_leap.go_away(self)
	_leap = null
