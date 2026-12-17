class_name RoomExit
extends Area2D
## Oda çıkışı (LDtk "Exit" varlığı). Oyuncu gövdesi içerideyken ve gerçekten çıkışın yanındaysa haber verir.
## (Fizik motoru bir kare eski konumu görebildiği için x mesafesine her karede bakılır.)

signal player_reached

const COLOR := Color(1.0, 0.82, 0.45, 0.18)
const MAX_X_DISTANCE := 24.0

var _player: Player = null


func setup(size: Vector2) -> void:
	collision_layer = 0
	collision_mask = 2  # sadece oyuncu gövdesi
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = Vector2(0, -size.y / 2.0)
	add_child(shape)
	var vis := ColorRect.new()
	vis.position = Vector2(-size.x / 2.0, -size.y)
	vis.size = size
	vis.color = COLOR
	vis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vis)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	var p := body as Player
	if p:
		_player = p


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null


func _physics_process(_delta: float) -> void:
	if _player and absf(_player.global_position.x - global_position.x) <= MAX_X_DISTANCE:
		_player = null
		player_reached.emit()
