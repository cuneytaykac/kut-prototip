class_name Hurtbox
extends Area2D
## R3 — Hasar alınabilen alan. Saldırılar sahibine doğrudan değil bu bileşene ulaşır;
## sahibi sinyalleri dinleyip kendi tepkisini verir.

signal hit_received(hit: HitData)
signal corruption_received(amount: int, source: StringName)

var active: bool = true   ## Ölü / devre dışı sahipler vurulamaz


func receive_hit(hit: HitData) -> void:
	if active:
		hit_received.emit(hit)


func receive_corruption(amount: int, source: StringName) -> void:
	if active:
		corruption_received.emit(amount, source)
