class_name InteractionZone
extends Area2D
## R3 — Etkileşim alanı: oyuncu içerideyken E (interact) basılınca haber verir.
## Ocak, Küçük İye, Sapma Kapısı ve Sunak bu bileşeni kullanır; oyuncuyu kendileri aramaz.

signal player_entered(player: Player)
signal player_exited(player: Player)
signal interacted(player: Player)

var player: Player = null   ## İçerideki oyuncu (yoksa null)


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2   # oyuncu gövdesi
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func has_player() -> bool:
	return player != null


func _on_body_entered(body: Node2D) -> void:
	var p := body as Player
	if p:
		player = p
		player_entered.emit(p)


func _on_body_exited(body: Node2D) -> void:
	if body == player:
		var p := player
		player = null
		player_exited.emit(p)


func _unhandled_input(event: InputEvent) -> void:
	if player and event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		interacted.emit(player)
