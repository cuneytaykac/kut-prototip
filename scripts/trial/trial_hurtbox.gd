class_name TrialHurtbox
extends Area2D
## Isı denemesi: vurulabilen alan. Sahibi `hit_received` sinyalini dinler.

signal hit_received(hit: TrialHit)

var active: bool = true


func receive(hit: TrialHit) -> void:
	if active:
		hit_received.emit(hit)
