class_name TargetDetector
extends Area2D
## R3 — Düşmanın görüş alanı. Oyuncu alana girince hedef olur, çıkınca bırakılır.

signal target_acquired(target: Player)
signal target_lost

const BLIND_FRAMES := 2      ## Oda kurulurken motor oyuncuyu bir kare eski odadaki yerinde görür: o sırada bakmaz

var target: Player = null
var _blind: int = BLIND_FRAMES


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2   # oyuncu gövdesi
	monitorable = false
	monitoring = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(_delta: float) -> void:
	_blind -= 1
	if _blind <= 0:
		monitoring = true
		set_physics_process(false)


func _on_body_entered(body: Node2D) -> void:
	var p := body as Player
	if p:
		target = p
		target_acquired.emit(p)


func _on_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
		target_lost.emit()
