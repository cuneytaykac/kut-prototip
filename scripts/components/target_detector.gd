class_name TargetDetector
extends Area2D
## R3 — Düşmanın görüş alanı. Oyuncu alana girince hedef olur, çıkınca bırakılır.

signal target_acquired(target: Player)
signal target_lost

var target: Player = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2   # oyuncu gövdesi
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	var p := body as Player
	if p:
		target = p
		target_acquired.emit(p)


func _on_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
		target_lost.emit()
